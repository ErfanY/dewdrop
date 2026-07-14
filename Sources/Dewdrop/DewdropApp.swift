import SwiftUI

/// Dewdrop — a native macOS 26 menu-bar app that reminds you to hydrate,
/// blink, and stand, rendered in Liquid Glass.
///
/// This is the app entry point. At this scaffold stage it stands up the two
/// primary scenes — the menu-bar status item and the main configuration
/// window — with placeholder content, just enough to confirm the project
/// builds and renders against the macOS 26 SDK. Behavior is layered in after
/// the architecture check-in.
@main
struct DewdropApp: App {
    var body: some Scene {
        // Menu-bar status item with a window-style popover.
        MenuBarExtra("Dewdrop", systemImage: "drop.fill") {
            MenuBarContentView()
        }
        .menuBarExtraStyle(.window)

        // Main configuration window, opened on demand.
        Window("Dewdrop", id: WindowID.main) {
            MainWindowView()
        }
        .windowResizability(.contentSize)
    }
}

/// Stable identifiers for windows we open programmatically.
enum WindowID {
    static let main = "dewdrop.main"
}
