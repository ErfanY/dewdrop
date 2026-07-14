import SwiftUI

/// Placeholder contents of the menu-bar popover.
///
/// Scaffold only: the real popover (status line, next-reminder times, quick
/// controls, "never full-screen" switch) is built after the architecture
/// check-in. Here it just proves the window-style MenuBarExtra renders and
/// can open the main window.
struct MenuBarContentView: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Dewdrop", systemImage: "drop.fill")
                .font(.headline)

            Text("Reminders will appear here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Divider()

            Button("Open Dewdrop…") {
                openWindow(id: WindowID.main)
            }

            Button("Quit Dewdrop") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding(16)
        .frame(width: 260)
    }
}
