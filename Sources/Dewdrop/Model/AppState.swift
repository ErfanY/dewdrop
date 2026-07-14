import Foundation
import Observation

/// Single source of truth for Dewdrop's runtime and configuration.
///
/// Owns the persisted `Settings`, the `ReminderScheduler`, and transient
/// runtime state (pause). Surfaces read from here; edits flow back through the
/// action methods, which persist and reschedule as needed.
@MainActor
@Observable
final class AppState {
    /// Persisted configuration. Mutating it saves and reschedules.
    var settings: Settings {
        didSet {
            guard settings != oldValue else { return }
            store.save(settings)
            scheduler.rescheduleAll()
        }
    }

    /// Global pause of all reminders (a coarse "off" switch; finer temporary
    /// disable / snooze semantics arrive with the smart-behavior step).
    var isPausedAll: Bool = false

    /// Mirror of the scheduler's next-fire clock, for countdown display.
    private(set) var nextFireDates: [ReminderKind: Date] = [:]

    @ObservationIgnored private let store: SettingsStore
    @ObservationIgnored private let presenter: ReminderPresenter
    @ObservationIgnored private var scheduler: ReminderScheduler!

    init(store: SettingsStore = SettingsStore(),
         presenter: ReminderPresenter = ConsolePresenter()) {
        self.store = store
        self.presenter = presenter
        self.settings = store.load()

        self.scheduler = ReminderScheduler(
            settingsProvider: { [weak self] in self?.settings ?? .default },
            fireGate: { [weak self] in self?.canFire ?? false },
            presenter: presenter
        )
        self.scheduler.onSchedule = { [weak self] dates in
            self?.nextFireDates = dates
        }
        self.scheduler.start()
    }

    /// Whether the engine is currently allowed to fire.
    var canFire: Bool { !isPausedAll }

    // MARK: - Actions

    func setPausedAll(_ paused: Bool) {
        isPausedAll = paused
        if !paused {
            // Re-arm cleanly so nothing fires the instant we resume.
            scheduler.rescheduleAll()
        }
    }

    func setNeverFullScreen(_ enabled: Bool) {
        settings.neverFullScreen = enabled
    }

    func setEnabled(_ kind: ReminderKind, _ enabled: Bool) {
        guard let index = settings.reminders.firstIndex(where: { $0.kind == kind }) else { return }
        settings.reminders[index].isEnabled = enabled
    }

    /// Replace a reminder wholesale (used by the configuration UI).
    func update(_ reminder: Reminder) {
        guard let index = settings.reminders.firstIndex(where: { $0.kind == reminder.kind }) else { return }
        settings.reminders[index] = reminder
    }

    func nextFireDate(for kind: ReminderKind) -> Date? {
        nextFireDates[kind]
    }
}
