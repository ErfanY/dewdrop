import Foundation
import IOKit

/// Reports how long the user has been idle (no keyboard/mouse input).
///
/// Uses the IOKit `HIDIdleTime` property, which is robust, requires no
/// permissions, and never touches the camera — purely local input-idle time.
/// The scheduler uses this to pause firing while you're away and to credit
/// time away toward the next break, so you aren't nagged the moment you return.
struct IdleMonitor {
    /// Seconds of continuous user inactivity, or 0 if it can't be read.
    func idleSeconds() -> TimeInterval {
        let service = IOServiceGetMatchingService(
            kIOMainPortDefault,
            IOServiceMatching("IOHIDSystem")
        )
        guard service != 0 else { return 0 }
        defer { IOObjectRelease(service) }

        guard let property = IORegistryEntryCreateCFProperty(
            service,
            "HIDIdleTime" as CFString,
            kCFAllocatorDefault,
            0
        )?.takeRetainedValue() as? NSNumber else {
            return 0
        }

        // HIDIdleTime is in nanoseconds.
        return TimeInterval(property.int64Value) / 1_000_000_000
    }
}
