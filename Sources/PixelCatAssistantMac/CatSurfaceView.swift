import AppKit
import PixelCatAssistantCore
import SwiftUI

// MARK: - 右键菜单弹出辅助（避免遮挡小猫）

/// 透明占位 NSView，捕获右键事件并在猫左上方弹出 NSMenu，
/// 不让 SwiftUI contextMenu 在小猫上方弹出遮挡。
private struct CatContextMenuView: NSViewRepresentable {
    var onOpenSettings: () -> Void
    var onRequestGoodbye: () -> Void

    func makeNSView(context: Context) -> RightClickView {
        let v = RightClickView()
        v.onOpenSettings = onOpenSettings
        v.onRequestGoodbye = onRequestGoodbye
        return v
    }

    func updateNSView(_ nsView: RightClickView, context: Context) {
        nsView.onOpenSettings = onOpenSettings
        nsView.onRequestGoodbye = onRequestGoodbye
    }

    final class RightClickView: NSView {
        var onOpenSettings: (() -> Void)?
        var onRequestGoodbye: (() -> Void)?

        override func rightMouseDown(with event: NSEvent) {
            let menu = NSMenu()
            menu.addItem(withTitle: "打开设置",   action: #selector(openSettings),   keyEquivalent: "")
            menu.addItem(withTitle: "退出小猫助手", action: #selector(requestGoodbye), keyEquivalent: "")
            menu.items.forEach { $0.target = self }

            // 在猫身体的左上角旁边弹出菜单，让菜单向左展开，避免出现在小猫上方
            // x = 0（左边缘），y = bounds.height（顶部）→ 菜单从顶部向上弹
            let loc = convert(event.locationInWindow, from: nil)
            // 强制在猫的上方但偏左侧弹出（第一项定位到弹出点）
            let popupPoint = NSPoint(x: loc.x - 10, y: bounds.height + 4)
            menu.popUp(positioning: menu.items.first, at: popupPoint, in: self)
        }

        @objc private func openSettings()   { onOpenSettings?() }
        @objc private func requestGoodbye() { onRequestGoodbye?() }
    }
}

// MARK: - CatSurfaceView

struct CatSurfaceView: View {
    @ObservedObject var state: AssistantState
    @State private var pendingSingleClick: Task<Void, Never>?

    var body: some View {
        // 整体布局：VStack 从上到下 = [设置面板（可选）] + [退出气泡（可选）] + [小猫区域]
        // 窗口底边固定贴 Dock，小猫始终在底部，向上依次展开
        VStack(spacing: 0) {
            // ── 设置面板区（仅设置模式显示，从小猫头顶向上展开）
            if state.isSettingsVisible {
                SettingsPanelView(state: state)
                    .frame(
                        width: CatWindowLayout.settingsPanelSize.width,
                        height: CatWindowLayout.settingsPanelSize.height
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            // ── 退出确认气泡区（仅 goodbye 模式显示，在小猫正上方）
            if state.mode == .goodbye && !state.isSettingsVisible {
                GoodbyeBubble(
                    catName: state.catName,
                    confirm: { state.confirmExit() },
                    cancel: { state.cancelExit() }
                )
                .frame(height: CatWindowLayout.goodbyeBubbleHeight)
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            // ── 小猫 + 普通气泡区（固定高度，始终在底部）
            catAndBubble
                .opacity(state.windowOpacity)
                .offset(x: state.patrolOffsetX)
                .frame(
                    width: CatWindowLayout.catOnly.size.width,
                    height: CatWindowLayout.catOnly.size.height
                )
        }
        .frame(
            width: currentLayout.size.width,
            height: currentLayout.size.height,
            alignment: .bottom
        )
        .onChange(of: state.shouldExit) { shouldExit in
            if shouldExit {
                NSApp.terminate(nil)
            }
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.82), value: state.isSettingsVisible)
        .animation(.spring(response: 0.28, dampingFraction: 0.82), value: state.mode == .goodbye)
        .animation(.easeInOut(duration: 0.18), value: state.speech)
        .animation(.linear(duration: 0.18), value: state.patrolOffsetX)
    }

    private var currentLayout: CatWindowLayout {
        if state.isSettingsVisible { return .settings }
        if state.mode == .goodbye { return .goodbye }
        return .catOnly
    }

    private var catAndBubble: some View {
        VStack(spacing: 10) {
            if let speech = state.speech {
                PixelSpeechBubble(text: speech.text)
                    .padding(.bottom, speech.top ? 10 : 0)
                    .transition(.scale.combined(with: .opacity))
            }

            PixelCatView(
                frame: state.catFrame,
                facing: state.facing,
                scale: state.catScale,
                skin: state.catSkin,
                highlighted: state.isHovered || state.mode == .reminding || state.mode == .acknowledge || state.mode == .wakingUp || state.mode == .acknowledgeExit
            )
            // fixedSize 确保猫本体的 hit area 只有实际像素大小（16×12 × scale），
            // 不会因为父容器宽度（640pt）而撑大，避免远处也触发 hover/tap
            .fixedSize()
            .overlay(alignment: .topTrailing) {
                if state.showZzz {
                    Text("Zzz . . .")
                        .font(.system(size: 18, weight: .black, design: .monospaced))
                        .foregroundStyle(.white)
                        .shadow(color: .black, radius: 0, x: 2, y: 2)
                        .offset(x: 36, y: -28)
                }
            }
            // 透明右键响应层：精确覆盖猫身体，菜单在左上角弹出不遮挡猫
            .overlay {
                CatContextMenuView(
                    onOpenSettings: { state.openSettings() },
                    onRequestGoodbye: { state.requestGoodbye() }
                )
            }
            .onHover { hovering in
                if hovering {
                    state.handleHoverEnter()
                } else {
                    state.handleHoverLeave()
                }
            }
            .simultaneousGesture(TapGesture(count: 2).onEnded {
                pendingSingleClick?.cancel()
                pendingSingleClick = nil
                state.handleCatDoubleTap()
            })
            .simultaneousGesture(TapGesture(count: 1).onEnded {
                pendingSingleClick?.cancel()
                pendingSingleClick = Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 250_000_000)
                    guard !Task.isCancelled else { return }
                    state.handleCatTap()
                    pendingSingleClick = nil
                }
            })
        }
        .padding(.bottom, CatWindowLayout.catBottomPadding)
        .frame(maxHeight: .infinity, alignment: .bottom)
    }
}

private struct PixelSpeechBubble: View {
    var text: String

    var body: some View {
        Text(text)
            .font(.system(size: 16, weight: .bold, design: .monospaced))
            .foregroundStyle(.black)
            .lineLimit(2)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background {
                ZStack {
                    // 偏移阴影层（像素风格硬阴影）
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.black)
                        .offset(x: 4, y: 4)
                    // 白色填充 + 内描边（strokeBorder 向内绘制，不与 fill 边缘重叠）
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.white)
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(.black, lineWidth: 3)
                }
            }
    }
}

private struct GoodbyeBubble: View {
    var catName: String
    var confirm: () -> Void
    var cancel: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text("和 \(catName) 拜拜么？")
                .font(.system(size: 15, weight: .black, design: .monospaced))
            HStack(spacing: 14) {
                Button("拜拜", action: confirm)
                    .buttonStyle(PixelChoiceButtonStyle(filled: true))
                Button("不吧", action: cancel)
                    .buttonStyle(PixelChoiceButtonStyle(filled: false))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background {
            ZStack {
                // 偏移阴影层（像素风格硬阴影）
                RoundedRectangle(cornerRadius: 4)
                    .fill(.black)
                    .offset(x: 4, y: 4)
                // 白色填充 + 内描边
                RoundedRectangle(cornerRadius: 4)
                    .fill(.white)
                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(.black, lineWidth: 3)
            }
        }
    }
}

private struct PixelChoiceButtonStyle: ButtonStyle {
    var filled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .bold, design: .monospaced))
            .foregroundStyle(filled ? .white : .black)
            .padding(.horizontal, 16)
            .padding(.vertical, 5)
            .background(filled ? Color.black : Color.white)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(.black, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
    }
}
