import AppKit
import SwiftUI

/// Owns the main configuration window as a real AppKit `NSWindow` hosting the
/// SwiftUI `MainWindowView`.
///
/// SwiftUI's `Window` scene refuses to auto-open at launch when a
/// `MenuBarExtra` is present, so we manage this window explicitly instead:
/// created and shown at launch, re-openable from the popover, and never
/// released on close so reopening is instant. Closing it hides the window (the
/// app stays alive in the menu bar); the `AppDelegate` drops the Dock icon in
/// response.
@MainActor
final class MainWindowController {
    private let appState: AppState
    private var window: NSWindow?

    init(appState: AppState) {
        self.appState = appState
    }

    func show() {
        if window == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 760, height: 500),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = "Dewdrop"
            window.isReleasedWhenClosed = false
            window.contentView = NSHostingView(
                rootView: MainWindowView().environment(appState)
            )
            window.setFrameAutosaveName("DewdropMainWindow")
            window.center()
            self.window = window
        }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
