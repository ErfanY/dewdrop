import AppKit

/// A borderless, transparent window that hosts the break overlay on a single
/// screen. Borderless windows can't become key by default, which we need so
/// the Skip/Done keyboard shortcuts (Esc/Return) work — hence the overrides.
final class BreakOverlayWindow: NSWindow {
    init(screen: NSScreen) {
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = false
        self.level = .screenSaver                 // above menu bar, Dock, normal windows
        self.ignoresMouseEvents = false
        self.isReleasedWhenClosed = false
        self.collectionBehavior = [
            .canJoinAllSpaces,      // show on whatever Space you're on
            .fullScreenAuxiliary,   // and over full-screen apps
            .stationary,
            .ignoresCycle,
        ]
        self.setFrame(screen.frame, display: true)
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}
