import AppKit

/// AppKit entry point: a SwiftUI `App` needs a scene, and a menu bar agent has none.
@main
enum PluckApp {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        // NSApplication holds its delegate weakly.
        withExtendedLifetime(delegate) { app.run() }
    }
}
