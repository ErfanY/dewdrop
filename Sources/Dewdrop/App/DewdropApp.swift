import SwiftUI

/// Dewdrop — a native macOS 26 menu-bar app that reminds you to hydrate,
/// blink, and stand, rendered in Liquid Glass.
///
/// The only SwiftUI scene is the menu-bar status item. The main configuration
/// window is managed by `AppDelegate`/`MainWindowController` as an AppKit
/// window, because SwiftUI's `Window` scene won't reliably open alongside a
/// `MenuBarExtra`. `AppState` is owned by the delegate so both the menu bar and
/// the window share one instance.
@main
struct DewdropApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("Dewdrop", systemImage: "drop.fill") {
            MenuBarContentView()
                .environment(appDelegate.appState)
        }
        .menuBarExtraStyle(.window)
    }
}
