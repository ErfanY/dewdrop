import SwiftUI

/// Contents of the menu-bar popover (window-style MenuBarExtra).
///
/// Shell stage: proves the popover renders and drives the two shell actions —
/// open the main window (which brings up the Dock icon via `AppDelegate`) and
/// quit. The real popover (status line, next-reminder times, quick controls,
/// "never full-screen" switch) is layered in with the reminder engine.
struct MenuBarContentView: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Dewdrop", systemImage: "drop.fill")
                .font(.headline)

            Text("Hydrate · Blink · Stand")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Divider()

            Button {
                openWindow(id: WindowID.main)
            } label: {
                Label("Open Dewdrop", systemImage: "gearshape")
            }

            Button(role: .destructive) {
                NSApplication.shared.terminate(nil)
            } label: {
                Label("Quit Dewdrop", systemImage: "power")
            }
        }
        .buttonStyle(.plain)
        .padding(16)
        .frame(width: 260)
    }
}
