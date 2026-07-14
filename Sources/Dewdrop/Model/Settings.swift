import Foundation

/// The full persisted configuration. Local only — never leaves the machine,
/// no activity tracking.
struct Settings: Codable, Sendable, Equatable {
    /// Ordered list of reminders (built-in and user-added).
    var reminders: [Reminder]

    /// Global override: when true, every `enforced` reminder degrades to a
    /// gentle nudge so nothing ever takes over the screen.
    var neverFullScreen: Bool

    init(reminders: [Reminder], neverFullScreen: Bool = false) {
        self.reminders = reminders
        self.neverFullScreen = neverFullScreen
    }

    /// Out-of-the-box configuration: one reminder per built-in preset.
    static var `default`: Settings {
        Settings(reminders: ReminderKind.allCases.map(Reminder.make(from:)))
    }

    func reminder(_ id: Reminder.ID) -> Reminder? {
        reminders.first { $0.id == id }
    }

    /// Clamp any out-of-range values from a decoded payload.
    mutating func normalize() {
        for index in reminders.indices where reminders[index].interval < Reminder.minimumInterval {
            reminders[index].interval = Reminder.minimumInterval
        }
    }
}
