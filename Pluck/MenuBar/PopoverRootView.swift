import AppKit
import SwiftUI

/// Empty popover shell. The toolbar, palettes list and full bottom bar arrive in M2.
struct PopoverRootView: View {
    static let size = CGSize(width: 320, height: 480)

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            Divider()
            HStack {
                Spacer()
                Button("Quit Pluck", systemImage: "power") {
                    NSApp.terminate(nil)
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .help("Quit Pluck")
            }
            .padding(.horizontal, 12)
            .frame(height: 36)
        }
        .frame(width: Self.size.width, height: Self.size.height)
    }
}
