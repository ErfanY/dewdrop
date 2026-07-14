import Foundation

/// Abstraction over how a fired reminder is surfaced to the user.
///
/// This lets the engine stay independent of presentation. Concrete presenters
/// are added in later steps:
///  - gentle  → system notification (UserNotifications), so Focus/DND suppress
///    it automatically.
///  - enforced → full-screen glass break overlay.
///
/// Until those land, `ConsolePresenter` provides an observable, testable
/// default so the scheduling logic can be exercised on its own.
@MainActor
protocol ReminderPresenter: AnyObject {
    func present(_ reminder: Reminder, style: InterruptionStyle)
}

/// Placeholder presenter: logs fires. Replaced by real notification/overlay
/// presenters in tasks #5–#7.
@MainActor
final class ConsolePresenter: ReminderPresenter {
    func present(_ reminder: Reminder, style: InterruptionStyle) {
        let stamp = ISO8601DateFormatter().string(from: Date())
        print("[\(stamp)] fire \(reminder.kind.rawValue) style=\(style.rawValue): \(reminder.title)")
    }
}
