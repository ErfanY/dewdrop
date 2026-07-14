import Foundation

/// Best-effort detection of whether a Focus (including Do Not Disturb) is
/// currently active.
///
/// macOS has no public API for this, so we read the local Focus assertion
/// store that the system writes. This is deliberately fail-open: if the file
/// is missing, unreadable, or in a shape we don't recognise, we report "not
/// active" so reminders still work. Per the agreed design (option a), gentle
/// reminders don't rely on this at all — they go through the system
/// notification centre, which suppresses them during Focus automatically. This
/// check is used only to avoid letting an *enforced* overlay take over the
/// screen while a Focus is on.
struct FocusMonitor {
    private var assertionsURL: URL {
        URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent("Library/DoNotDisturb/DB/Assertions.json")
    }

    /// True if a Focus/DND assertion appears to be active right now.
    func isActive() -> Bool {
        guard let data = try? Data(contentsOf: assertionsURL),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let dataArray = root["data"] as? [[String: Any]],
              let first = dataArray.first else {
            return false
        }
        // An active Focus leaves one or more assertion records here.
        if let records = first["storeAssertionRecords"] as? [[String: Any]] {
            return !records.isEmpty
        }
        return false
    }
}
