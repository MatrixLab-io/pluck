import AppKit
import SwiftUI

@MainActor
final class StatusItemController: NSObject {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let popover = NSPopover()

    override init() {
        super.init()

        popover.behavior = .transient
        popover.contentSize = PopoverRootView.size
        popover.contentViewController = NSHostingController(rootView: PopoverRootView())

        guard let button = statusItem.button else { return }
        button.image = NSImage(systemSymbolName: "eyedropper", accessibilityDescription: "Pluck")
        // TODO(M2): split into icon (pick) and chevron (menu) hit areas, feature A1.
        button.target = self
        button.action = #selector(togglePopover)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    @objc private func togglePopover(_ sender: NSStatusBarButton) {
        if popover.isShown {
            popover.performClose(sender)
        } else {
            NSApp.activate()
            popover.show(relativeTo: sender.bounds, of: sender, preferredEdge: .minY)
        }
    }
}
