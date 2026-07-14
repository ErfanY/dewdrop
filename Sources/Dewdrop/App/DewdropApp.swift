import SwiftUI

/// Dewdrop — a native macOS 26 menu-bar app that reminds you to hydrate,
/// blink, and stand, rendered in Liquid Glass.
///
/// Entry point. Two scenes: the always-present menu-bar status item, and a
/// main configuration window opened on demand. Dock presence is managed by
/// `AppDelegate` (see dock behavior "ii": Dock icon while the window is open,
/// menu-bar-only when it's closed).
@main
struct DewdropApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var appState = AppState()

    var body: some Scene {
        // Menu-bar status item with a window-style (glass) popover.
        MenuBarExtra("Dewdrop", systemImage: "drop.fill") {
            MenuBarContentView()
                .environment(appState)
        }
        .menuBarExtraStyle(.window)

        // Main configuration window, opened on demand from the popover.
        Window("Dewdrop", id: WindowID.main) {
            MainWindowView()
                .environment(appState)
        }
        .windowResizability(.contentSize)
    }
}

/// Stable identifiers for windows we open programmatically.
enum WindowID {
    static let main = "dewdrop.main"
}
