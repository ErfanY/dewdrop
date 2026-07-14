import Foundation

/// Local persistence for `Settings` via `UserDefaults` (JSON-encoded).
///
/// Deliberately simple and offline: no network, no analytics, no history.
struct SettingsStore {
    private let key = "dewdrop.settings.v2"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> Settings {
        guard let data = defaults.data(forKey: key) else {
            return .default
        }
        do {
            var settings = try JSONDecoder().decode(Settings.self, from: data)
            settings.normalize()
            return settings
        } catch {
            // Corrupt payload: fall back to defaults rather than crash.
            return .default
        }
    }

    func save(_ settings: Settings) {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        defaults.set(data, forKey: key)
    }
}
