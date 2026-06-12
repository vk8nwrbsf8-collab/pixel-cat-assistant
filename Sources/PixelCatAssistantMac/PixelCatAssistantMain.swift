import AppKit

@main
struct PixelCatAssistantMain {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        let delegate = PixelCatAppDelegate()

        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}
