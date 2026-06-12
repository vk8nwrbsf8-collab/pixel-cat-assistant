import AppKit
import Combine
import CoreGraphics
import PixelCatAssistantCore
import SwiftUI

// MARK: - 透明区域穿透 Panel

/// NSPanel 子类：基于几何矩形判断，让小猫窗口的透明区域鼠标事件穿透到下方窗口。
///
/// 实现原理：
/// - 维护一个「活跃内容矩形」列表（小猫本体、气泡、设置面板等）
/// - 对鼠标按下事件，判断点击是否落在任意活跃矩形内
/// - 若不在任何矩形内，通过 ignoresMouseEvents + CGEventPost 把事件穿透给下层
/// - FloatingCatWindowController 在每次布局变化时更新 activeRects
final class FloatingPanel: NSPanel {

    /// 当前活跃的可响应区域（窗口坐标系，origin=左下角）
    /// 由 FloatingCatWindowController 在布局变化时更新
    var activeRects: [CGRect] = []

    override func sendEvent(_ event: NSEvent) {
        // 只对鼠标按下事件做穿透判断；其他事件正常处理
        let mouseDownTypes: [NSEvent.EventType] = [
            .leftMouseDown, .rightMouseDown, .otherMouseDown
        ]
        guard mouseDownTypes.contains(event.type) else {
            super.sendEvent(event)
            return
        }

        let loc = event.locationInWindow   // 窗口坐标（左下原点）

        // 检查点击是否落在任意活跃矩形内
        let inActiveArea = activeRects.contains { $0.contains(loc) }
        if inActiveArea {
            super.sendEvent(event)
        } else {
            passEventThrough(event)
        }
    }

    /// 将事件以 CGEvent 方式重新投递，绕过本窗口直接传递给下层（包括其他 app 的窗口）。
    /// 步骤：
    ///   1. 把本窗口临时设为 ignoresMouseEvents = true（本窗口不再拦截事件）
    ///   2. 用 CGEventPost(.cgSessionEventTap) 重新发送事件到用户 session
    ///      （.cgSessionEventTap 不需要 Accessibility 权限）
    ///   3. 系统找到鼠标下方的下一个窗口并把事件交给它
    ///   4. 下一帧恢复 ignoresMouseEvents = false
    private func passEventThrough(_ event: NSEvent) {
        guard let cgEvent = event.cgEvent?.copy() else { return }
        ignoresMouseEvents = true
        cgEvent.post(tap: .cgSessionEventTap)
        DispatchQueue.main.async { [weak self] in
            self?.ignoresMouseEvents = false
        }
    }
}

// MARK: - FloatingCatWindowController

final class FloatingCatWindowController: NSWindowController, NSWindowDelegate {
    private let state: AssistantState
    private var cancellables = Set<AnyCancellable>()
    private var screenChangeObserver: NSObjectProtocol?

    /// 轮询定时器：定期同步 visibleFrame（兜底，处理 Dock 固定/隐藏模式切换）
    private var dockWatchTimer: Timer?
    /// 上一次记录的 visibleFrame.minY
    private var lastKnownVisibleMinY: Double = 0
    /// 全局鼠标事件监听器（用于感知鼠标进入屏幕底部热区）
    private var mouseMonitor: Any?
    /// 上次记录的 Dock 高度（Dock 固定时记录，用于弹出动画目标）
    private var anticipatedDockHeight: Double = 0
    /// 高频短时轮询定时器（用于等 visibleFrame 最终落定后精确对齐）
    private var burstPollTimer: Timer?
    /// 高频轮询结束时间
    private var burstPollEndTime: Date = .distantPast
    /// 鼠标进入热区的时间戳（用于防止重复触发弹出动画）
    private var hotZoneEnteredAt: Date = .distantPast
    /// 鼠标离开热区的时间戳（用于触发收回动画）
    private var hotZoneLeftAt: Date = .distantPast
    /// 当前是否正在执行弹出动画
    private var isDockRising = false
    /// 当前是否正在执行收回动画
    private var isDockFalling = false
    /// 鼠标是否在底部热区内
    private var isInHotZone = false

    init(state: AssistantState) {
        self.state = state

        let contentView = CatSurfaceView(state: state)
        let hostingView = NSHostingView(rootView: contentView)
        let initialFrame = Self.initialFrame(state: state)
        // 使用 FloatingPanel（NSPanel 子类）以支持透明区域鼠标穿透
        let panel = FloatingPanel(
            contentRect: initialFrame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        panel.contentView = hostingView
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.level = state.alwaysOnTop ? .floating : .normal
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isMovableByWindowBackground = false  // 禁止拖动
        panel.ignoresMouseEvents = false
        panel.alphaValue = 1  // 窗口始终不透明；透明度由 SwiftUI 层单独控制

        super.init(window: panel)
        panel.delegate = self

        state.$alwaysOnTop
            .sink { [weak panel] alwaysOnTop in
                panel?.level = alwaysOnTop ? .floating : .normal
            }
            .store(in: &cancellables)

        // windowOpacity 仅作用于 SwiftUI 视图层（PixelCatView），窗口本身始终不透明
        // 不再订阅 windowOpacity → panel.alphaValue

        state.$isSettingsVisible
            .sink { [weak self] isVisible in
                guard let self else { return }
                // 设置面板优先级最高；goodbye 模式时若打开设置，也用 settings 布局
                if isVisible {
                    self.resizeWindow(for: .settings)
                } else if self.state.mode == .goodbye {
                    self.resizeWindow(for: .goodbye)
                } else {
                    self.resizeWindow(for: .catOnly)
                }
                self.updateActiveRects()
            }
            .store(in: &cancellables)

        state.$mode
            .sink { [weak self] mode in
                guard let self else { return }
                guard !self.state.isSettingsVisible else { return }
                switch mode {
                case .goodbye:
                    self.resizeWindow(for: .goodbye)
                default:
                    self.resizeWindow(for: .catOnly)
                }
                self.updateActiveRects()
            }
            .store(in: &cancellables)

        // 巡逻偏移变化时更新活跃区域（小猫位置会移动）
        state.$patrolOffsetX
            .sink { [weak self] _ in self?.updateActiveRects() }
            .store(in: &cancellables)

        // 气泡出现/消失时更新活跃区域
        state.$speech
            .sink { [weak self] _ in self?.updateActiveRects() }
            .store(in: &cancellables)

        // 监听屏幕参数变化（Dock 固定/自动隐藏模式切换、显示器增减等）
        screenChangeObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.syncWindowToDockedEdge(animated: true)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        dockWatchTimer?.invalidate()
        burstPollTimer?.invalidate()
        if let monitor = mouseMonitor {
            NSEvent.removeMonitor(monitor)
        }
        if let observer = screenChangeObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    // MARK: - NSWindowDelegate

    func windowDidMove(_ notification: Notification) {
        // 窗口不可拖动（isMovableByWindowBackground = false）
        // 此回调仅在程序内部调整窗口位置时触发，无需处理
    }

    func persistWindowPosition() {
        // 窗口位置由 Dock 边缘计算，不需要手动持久化
    }

    // MARK: - Dock Watch

    /// 启动 Dock 跟随。
    /// 弹出策略：读取 com.apple.dock 的 autohide-delay / autohide-time-modifier，
    /// 用 CAAnimation 模拟相同的延迟 + ease-out 动画，与 Dock 动作在时间上对齐。
    /// 收回策略：visibleFrame 落地后立即精确对齐（兜底轮询）。
    func startDockWatcher() {
        guard let screen = Self.targetScreen else { return }
        lastKnownVisibleMinY = screen.visibleFrame.minY
        anticipatedDockHeight = Self.knownDockHeight(screen: screen)
        startMouseMonitor()
        startPollingTimer()
    }

    // MARK: - 鼠标热区监听

    private func startMouseMonitor() {
        if let old = mouseMonitor { NSEvent.removeMonitor(old) }
        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] event in
            self?.handleMouseMoved(event: event)
        }
    }

    private func handleMouseMoved(event: NSEvent) {
        guard let screen = Self.targetScreen, let window else { return }

        // Dock 已固定：不需要模拟动画（visibleFrame 实时反映正确高度）
        let visibleMinY = screen.visibleFrame.minY
        if visibleMinY > screen.frame.minY + 1 { return }

        let globalMouse = NSEvent.mouseLocation
        let screenBottom = screen.frame.minY
        let nowInHotZone = globalMouse.y <= screenBottom + 20
        let dockParams = Self.dockAnimationParams()

        if nowInHotZone && !isInHotZone {
            // ── 进入热区 ──
            isInHotZone = true
            isDockFalling = false   // 取消正在进行的收回动画

            // 防止弹出动画刚结束就再次触发
            let totalCycle = dockParams.delay + dockParams.duration + 0.2
            guard Date().timeIntervalSince(hotZoneEnteredAt) > totalCycle else { return }

            hotZoneEnteredAt = Date()
            let dockH = anticipatedDockHeight > 1 ? anticipatedDockHeight : Self.knownDockHeight(screen: screen)
            let fromY = window.frame.origin.y
            let toY   = screenBottom + dockH

            animateCat(window: window, fromY: fromY, toY: toY,
                       delay: dockParams.delay, duration: dockParams.duration,
                       rising: true)
            startBurstPoll(duration: dockParams.delay + dockParams.duration + 0.6)

        } else if !nowInHotZone && isInHotZone {
            // ── 离开热区 ──
            isInHotZone = false
            isDockRising = false    // 取消正在进行的弹出动画

            hotZoneLeftAt = Date()
            let fromY = window.frame.origin.y
            let toY   = screenBottom  // 目标：回到屏幕底部

            // 只有小猫已经被抬起才需要收回（避免未弹出就收回造成跳动）
            guard fromY > screenBottom + 4 else { return }

            // Dock 收回：无延迟，与 Dock 动画同步收回
            animateCat(window: window, fromY: fromY, toY: toY,
                       delay: 0, duration: dockParams.duration,
                       rising: false)
            startBurstPoll(duration: dockParams.duration + 0.4)
        }
    }

    /// 通用动画驱动：60fps Timer + ease-out 插值，模拟 Dock 弹出（rising=true）或收回（rising=false）。
    private func animateCat(window: NSWindow, fromY: Double, toY: Double,
                             delay: TimeInterval, duration: TimeInterval, rising: Bool) {
        if rising {
            isDockRising = true
            isDockFalling = false
        } else {
            isDockFalling = true
            isDockRising = false
        }

        let start = CACurrentMediaTime() + delay
        let end   = start + duration

        var animTimer: Timer?
        animTimer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self, weak window] t in
            guard let self, let window else { t.invalidate(); return }

            // 若被反向动画取消，立即停止
            let stillValid = rising ? self.isDockRising : self.isDockFalling
            guard stillValid else { t.invalidate(); return }

            let now = CACurrentMediaTime()
            if now < start { return }   // 延迟阶段，等待
            if now >= end {
                var f = window.frame; f.origin.y = toY
                window.setFrame(f, display: true, animate: false)
                if rising  { self.isDockRising  = false }
                else       { self.isDockFalling = false }
                t.invalidate()
                return
            }
            let progress = (now - start) / duration
            let eased = 1.0 - pow(1.0 - progress, 3.0)
            let y = fromY + (toY - fromY) * eased
            var f = window.frame; f.origin.y = y
            window.setFrame(f, display: true, animate: false)
        }
        RunLoop.main.add(animTimer!, forMode: .common)
    }

    // MARK: - 兜底轮询（visibleFrame 落定后精确对齐）

    private func startBurstPoll(duration: TimeInterval) {
        let endTime = Date().addingTimeInterval(duration)
        if endTime > burstPollEndTime { burstPollEndTime = endTime }
        guard burstPollTimer == nil || !(burstPollTimer?.isValid ?? false) else { return }
        burstPollTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            if Date() > self.burstPollEndTime {
                timer.invalidate()
                self.burstPollTimer = nil
                return
            }
            self.syncFromVisibleFrame()
        }
        RunLoop.main.add(burstPollTimer!, forMode: .common)
    }

    private func startPollingTimer() {
        dockWatchTimer?.invalidate()
        dockWatchTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.syncFromVisibleFrame()
        }
        RunLoop.main.add(dockWatchTimer!, forMode: .common)
    }

    /// visibleFrame 落定后精确对齐窗口（处理 Dock 收回、固定/隐藏切换）
    private func syncFromVisibleFrame() {
        guard let screen = Self.targetScreen, let window else { return }
        let currentVisibleMinY = screen.visibleFrame.minY

        // 记录 Dock 固定时的精确高度
        if currentVisibleMinY > screen.frame.minY + 1 {
            anticipatedDockHeight = currentVisibleMinY - screen.frame.minY
        }

        guard abs(currentVisibleMinY - lastKnownVisibleMinY) > 0.5 else { return }
        lastKnownVisibleMinY = currentVisibleMinY

        // visibleFrame 变化：动画正在跑时让动画收尾，否则立即精确对齐
        if !isDockRising && !isDockFalling {
            let targetY = currentVisibleMinY
            guard abs(window.frame.origin.y - targetY) > 0.5 else { return }
            var f = window.frame; f.origin.y = targetY
            window.setFrame(f, display: true, animate: false)
        }
    }

    // MARK: - Dock 动画参数

    /// 读取 com.apple.dock 中用户自定义的延迟和动画时长。
    /// autohide-delay 默认 0.5s；autohide-time-modifier 默认 1.0（乘数）。
    static func dockAnimationParams() -> (delay: TimeInterval, duration: TimeInterval) {
        let defaults = UserDefaults(suiteName: "com.apple.dock")
        let delay    = defaults?.double(forKey: "autohide-delay") ?? 0.0
        // 实测：delay key 不存在时系统默认约 0.5s；存在但为 0 则无延迟
        let rawDelay = (defaults?.object(forKey: "autohide-delay") != nil) ? delay : 0.5
        let modifier = defaults?.double(forKey: "autohide-time-modifier") ?? 1.0
        // Dock 弹出动画本身约 0.5s * modifier
        let duration = 0.5 * (modifier > 0 ? modifier : 1.0)
        return (rawDelay, duration)
    }

    // MARK: - Dock Edge Snapping

    func snapToDockedEdge(animated: Bool = false) {
        syncWindowToDockedEdge(animated: animated)
    }

    private func syncWindowToDockedEdge(animated: Bool) {
        guard let window, let screen = Self.targetScreen else { return }
        let targetY = Self.catWindowBottomY(screen: screen)
        lastKnownVisibleMinY = screen.visibleFrame.minY

        let currentFrame = window.frame
        let newFrame = NSRect(
            x: screen.frame.midX - currentFrame.width / 2,
            y: targetY,
            width: currentFrame.width,
            height: currentFrame.height
        )
        if animated {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.2
                ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                window.animator().setFrame(newFrame, display: true)
            }
        } else {
            window.setFrame(newFrame, display: true, animate: false)
        }
    }

    // MARK: - Helpers

    /// 优先返回内建显示器（MacBook 内屏），如不存在则回退到 NSScreen.main。
    static var targetScreen: NSScreen? {
        let builtIn = NSScreen.screens.first { screen in
            guard let screenNumber = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID else { return false }
            return CGDisplayIsBuiltin(screenNumber) != 0
        }
        return builtIn ?? NSScreen.main
    }

    /// 返回小猫窗口 Y 原点（底边贴合位置）。
    /// 直接使用 visibleFrame.minY：Dock 固定时为 Dock 高度，收起时为 0，弹出完成后跳变到 Dock 高度。
    static func catWindowBottomY(screen: NSScreen) -> Double {
        return screen.visibleFrame.minY
    }

    /// 获取 Dock 高度的估算值，用于鼠标触底时的预判上移目标。
    /// 优先使用 visibleFrame（Dock 固定时最准确）；
    /// 否则从 com.apple.dock tilesize 推算（tilesize + 11pt margin）；
    /// 最终兜底为 78pt。
    static func knownDockHeight(screen: NSScreen) -> Double {
        let dockH = screen.visibleFrame.minY - screen.frame.minY
        if dockH > 1 { return dockH }
        // 从 Dock plist 读取图标大小
        if let tileSize = UserDefaults(suiteName: "com.apple.dock")?.double(forKey: "tilesize"),
           tileSize > 10 {
            // tilesize + ~11pt 系统 inset/margin
            return tileSize + 11
        }
        return 78  // 安全兜底（tilesize 默认 54 + 11 = 65，+余量）
    }

    private static func initialFrame(state: AssistantState) -> NSRect {
        let size = CatWindowLayout.catOnly.size
        guard let screen = targetScreen else {
            return NSRect(x: 0, y: 0, width: size.width, height: size.height)
        }

        let targetY = catWindowBottomY(screen: screen)

        if state.savedWindowX != 0 {
            let clampedX = max(screen.frame.minX, min(state.savedWindowX, screen.frame.maxX - size.width))
            return NSRect(x: clampedX, y: targetY, width: size.width, height: size.height)
        }

        return NSRect(
            x: screen.frame.midX - size.width / 2,
            y: targetY,
            width: size.width,
            height: size.height
        )
    }

    private func resizeWindow(for layout: CatWindowLayout) {
        guard let window else { return }
        let oldFrame = window.frame
        let newSize = layout.size
        // ── 关键：锚定当前窗口底边（minY），不重新计算 targetY ──
        // 避免点击/右键时因重新读取 visibleFrame 导致窗口位置跳变（闪动）。
        // 底边只由 Dock 动画逻辑（animateCat / syncFromVisibleFrame）负责更新。
        let newOrigin = NSPoint(
            x: oldFrame.midX - newSize.width / 2,
            y: oldFrame.minY          // 保持底边不变，向上扩展高度
        )
        window.setFrame(NSRect(origin: newOrigin, size: newSize), display: true, animate: false)
        updateActiveRects()
    }

    // MARK: - 活跃命中区域更新

    /// 计算当前布局下的可响应矩形列表，更新到 FloatingPanel.activeRects。
    ///
    /// 窗口坐标系：origin = 左下角，Y 向上增大。
    /// 计算规则：
    ///   - 小猫本体：宽约 catScale×16 + 横向 padding，Y 从底部 catBottomPadding 到猫高
    ///   - 气泡（若存在）：猫上方，约 120×60pt，随巡逻偏移平移
    ///   - 设置面板：整个窗口宽高（设置模式下窗口本身已缩小到面板尺寸）
    ///   - goodbye 气泡：居中，约 200×100pt，位于猫上方
    func updateActiveRects() {
        guard let panel = window as? FloatingPanel else { return }
        let winSize = panel.frame.size

        // ── 参数 ──
        let scale        = state.catScale          // 默认 5
        // 猫精灵像素格为 16 列 × 12 行，再加少量 padding 作为命中缓冲
        let catW         = scale * 16 + 12         // 像素猫宽（16列）+ 左右各 6pt padding
        let catH         = scale * 12 + 10         // 像素猫高（12行）+ 上下各 5pt padding
        let bottomPad    = CatWindowLayout.catBottomPadding
        let patrolOffset = state.patrolOffsetX
        let winCenterX   = winSize.width / 2

        // 小猫中心 X（窗口坐标）= 窗口中心 + 巡逻偏移
        let catCenterX = winCenterX + patrolOffset
        let catRect = CGRect(
            x: catCenterX - catW / 2,
            y: bottomPad,
            width: catW,
            height: catH
        )

        var rects: [CGRect] = [catRect]

        // 气泡（若存在）：猫正上方，宽约 180pt（含 padding），高约 70pt
        if state.speech != nil {
            let bubbleW = 200.0
            let bubbleH = 70.0
            let bubbleRect = CGRect(
                x: catCenterX - bubbleW / 2,
                y: bottomPad + catH,
                width: bubbleW,
                height: bubbleH
            )
            rects.append(bubbleRect)
        }

        if state.isSettingsVisible {
            // 设置模式：整个窗口都是面板内容
            rects = [CGRect(origin: .zero, size: winSize)]
        } else if state.mode == .goodbye {
            // goodbye 气泡：居中，宽 200，高 goodbyeBubbleHeight，紧贴猫顶部
            let gbW = 220.0
            let gbH = CatWindowLayout.goodbyeBubbleHeight + 20
            let gbRect = CGRect(
                x: winCenterX - gbW / 2,
                y: bottomPad + catH,
                width: gbW,
                height: gbH
            )
            rects.append(gbRect)
        }

        panel.activeRects = rects
    }
}
