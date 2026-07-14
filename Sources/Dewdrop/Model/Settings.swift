import Foundation

/// The full persisted configuration. Local only — never leaves the machine,
/// no activity tracking.
struct Settings: Codable, Sendable, Equatable {
    var reminders: [Reminder]

    /// Global override: when true, every `enforced` reminder degrades to a
    /// gentle nudge so nothing ever takes over the screen.
    var neverFullScreen: Bool

    init(reminders: [Reminder], neverFullScreen: Bool = false) {
        self.reminders = reminders
        self.neverFullScreen = neverFullScreen
    }

    /// Out-of-the-box configuration: one reminder per kind with placeholder
    /// content and sensible default cadence/interruption.
    static var `default`: Settings {
        Settings(reminders: ReminderKind.allCases.map(Reminder.makeDefault))
    }

    /// Convenience accessor by kind.
    func reminder(_ kind: ReminderKind) -> Reminder? {
        reminders.first { $0.kind == kind }
    }

    /// Backfill any kinds missing from a decoded payload (forward-compat if we
    /// add reminder kinds later).
    mutating func normalize() {
        for kind in ReminderKind.allCases where reminder(kind) == nil {
            reminders.append(.makeDefault(kind))
        }
        // Keep a stable order matching ReminderKind.allCases.
        reminders.sort { a, b in
            let order = ReminderKind.allCases
            return order.firstIndex(of: a.kind)! < order.firstIndex(of: b.kind)!
        }
    }
}
