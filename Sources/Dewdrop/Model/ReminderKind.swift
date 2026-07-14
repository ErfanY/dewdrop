import Foundation

/// The three things Dewdrop reminds you to do.
///
/// The user-facing content (title/message) and cadence here are neutral
/// **placeholders** — final wording and intervals are the user's decision and
/// are edited later in the configuration window. These defaults just give the
/// engine something sensible to run with out of the box.
enum ReminderKind: String, CaseIterable, Codable, Identifiable, Sendable {
    case hydrate
    case blink
    case stand

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .hydrate: "drop.fill"
        case .blink:   "eye"
        case .stand:   "figure.stand"
        }
    }

    /// Placeholder title (TBD by user).
    var defaultTitle: String {
        switch self {
        case .hydrate: "Time to hydrate"
        case .blink:   "Blink and look away"
        case .stand:   "Stand up"
        }
    }

    /// Placeholder body (TBD by user).
    var defaultMessage: String {
        switch self {
        case .hydrate: "Take a few sips of water."
        case .blink:   "Rest your eyes — look about 20 feet away for 20 seconds."
        case .stand:   "Stand, stretch, and move for a minute."
        }
    }

    /// Placeholder cadence in seconds (TBD by user).
    var defaultInterval: TimeInterval {
        switch self {
        case .hydrate: 30 * 60   // 30 min
        case .blink:   20 * 60   // 20 min (20-20-20)
        case .stand:   45 * 60   // 45 min
        }
    }
}
