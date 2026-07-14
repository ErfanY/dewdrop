import Foundation
import Observation

/// Single source of truth for Dewdrop's runtime and configuration.
///
/// Owns the persisted `Settings`, the `ReminderScheduler`, the idle monitor,
/// and transient runtime state (pause / snooze). Surfaces read from here;
/// edits flow back through the action methods, which persist and reschedule as
/// needed.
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

    /// Indefinite pause of all reminders (a coarse "off" switch).
    var isPausedAll: Bool = false

    /// When set and in the future, reminders are snoozed until this instant.
    /// Cleared automatically once it passes.
    private(set) var snoozedUntil: Date?

    /// Mirror of the scheduler's next-fire clock, for countdown display.
    private(set) var nextFireDates: [Reminder.ID: Date] = [:]

    /// Set by the app to present the main configuration window.
    @ObservationIgnored var showMainWindow: (() -> Void)?

    @ObservationIgnored private let store: SettingsStore
    @ObservationIgnored private let presenter: ReminderPresenter
    @ObservationIgnored private let notifier = NotificationService()
    @ObservationIgnored private let idleMonitor = IdleMonitor()
    @ObservationIgnored private var scheduler: ReminderScheduler!

    /// - Parameter presenter: overridable for testing; defaults to the real
    ///   `SystemPresenter` wired to system notifications for gentle nudges.
    init(store: SettingsStore = SettingsStore(),
         presenter: ReminderPresenter? = nil) {
        self.store = store
        self.settings = store.load()

        let systemPresenter = SystemPresenter()
        self.presenter = presenter ?? systemPresenter

        // Wire gentle nudges to system notifications (Focus/DND-aware).
        let notifier = self.notifier
        systemPresenter.onGentle = { reminder in
            notifier.post(reminder)
        }
        notifier.requestAuthorization()

        let idle = self.idleMonitor
        self.scheduler = ReminderScheduler(
            settingsProvider: { [weak self] in self?.settings ?? .default },
            fireGate: { [weak self] in self?.canFire ?? false },
            idleProvider: { idle.idleSeconds() },
            presenter: self.presenter
        )
        self.scheduler.onSchedule = { [weak self] dates in
            self?.nextFireDates = dates
        }
        self.scheduler.start()
    }

    /// Whether the engine is currently allowed to fire.
    var canFire: Bool {
        if isPausedAll { return false }
        if let until = snoozedUntil, Date() < until { return false }
        return true
    }

    /// Human-readable current state for the popover header.
    var statusSummary: String {
        if isPausedAll { return "Paused" }
        if let until = snoozedUntil, Date() < until { return "Snoozed" }
        return "Active"
    }

    // MARK: - Actions

    func setPausedAll(_ paused: Bool) {
        isPausedAll = paused
        if !paused {
            snoozedUntil = nil
            scheduler.rescheduleAll()
        }
    }

    /// Snooze every reminder for a duration (temporary quiet window).
    func snoozeAll(for duration: TimeInterval) {
        let until = Date().addingTimeInterval(duration)
        snoozedUntil = until
        scheduler.deferAll(until: until)
    }

    /// Clear an active snooze and resume normal cadence.
    func resume() {
        snoozedUntil = nil
        isPausedAll = false
        scheduler.rescheduleAll()
    }

    /// Snooze a single reminder by pushing its next fire out.
    func snooze(_ id: Reminder.ID, for duration: TimeInterval) {
        scheduler.arm(id, interval: duration)
    }

    func setNeverFullScreen(_ enabled: Bool) {
        settings.neverFullScreen = enabled
    }

    func setEnabled(_ id: Reminder.ID, _ enabled: Bool) {
        guard let index = settings.reminders.firstIndex(where: { $0.id == id }) else { return }
        settings.reminders[index].isEnabled = enabled
    }

    /// Replace a reminder wholesale (used by the configuration UI).
    func update(_ reminder: Reminder) {
        guard let index = settings.reminders.firstIndex(where: { $0.id == reminder.id }) else { return }
        settings.reminders[index] = reminder
    }

    /// Add a new blank reminder and return its id (for selecting it in the UI).
    @discardableResult
    func addReminder() -> Reminder.ID {
        let reminder = Reminder.makeCustom()
        settings.reminders.append(reminder)
        return reminder.id
    }

    /// Remove a reminder.
    func removeReminder(_ id: Reminder.ID) {
        settings.reminders.removeAll { $0.id == id }
    }

    func nextFireDate(for id: Reminder.ID) -> Date? {
        nextFireDates[id]
    }
}
