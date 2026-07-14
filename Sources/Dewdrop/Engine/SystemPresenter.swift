import Foundation

/// The production presenter.
///
///  - `enforced` → full-screen glass break overlay (implemented here).
///  - `gentle`   → handed to `onGentle`, which the app wires to system
///    notifications in the smart-behavior step so Focus/DND suppress them.
///    Until then it falls back to a console log.
@MainActor
final class SystemPresenter: ReminderPresenter {
    private let overlay = BreakOverlayController()

    /// Set by the app to deliver gentle nudges (system notifications). When
    /// nil, gentle fires are logged.
    var onGentle: ((Reminder) -> Void)?

    func present(_ reminder: Reminder, style: InterruptionStyle) {
        switch style {
        case .enforced:
            overlay.show(for: reminder)
        case .gentle:
            if let onGentle {
                onGentle(reminder)
            } else {
                let stamp = ISO8601DateFormatter().string(from: Date())
                print("[\(stamp)] gentle \(reminder.kind.rawValue): \(reminder.title)")
            }
        }
    }
}
