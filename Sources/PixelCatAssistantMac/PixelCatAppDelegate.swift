import AppKit
import PixelCatAssistantCore

@MainActor
final class PixelCatAppDelegate: NSObject, NSApplicationDelegate {
    private let state = AssistantState()
    private var floatingWindowController: FloatingCatWindowController?
    private var eventMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // ── 单实例保护：已有同名进程则退出自身 ──
        // 用进程名匹配（比 bundleID 更可靠，兼容 SPM 打包没有 Info.plist 的情况）
        let myPID  = ProcessInfo.processInfo.processIdentifier
        let myName = ProcessInfo.processInfo.processName
        let duplicates = NSWorkspace.shared.runningApplications.filter {
            $0.localizedName == myName && $0.processIdentifier != myPID
        }
        if !duplicates.isEmpty {
            NSApp.terminate(nil)
            return
        }

        let controller = FloatingCatWindowController(state: state)
        floatingWindowController = controller
        controller.showWindow(nil)
        controller.startDockWatcher()  // 开始轮询 Dock 弹出/收回，自动跟随
        controller.updateActiveRects() // 初始化可响应区域（透明区域穿透判断依据）
        state.start()

        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved, .keyDown]) { [weak state] _ in
            Task { @MainActor in
                state?.recordActivity()
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }
        floatingWindowController?.persistWindowPosition()
        state.stop()
    }
}
