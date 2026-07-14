import AppKit

/// A single, subtle system chime for the enforced break overlay.
///
/// Gentle reminders already carry the standard notification sound (when their
/// sound toggle is on); this covers the overlay path so an enforced break has a
/// soft audible cue too. Deliberately minimal — one quiet system sound, no
/// custom audio assets.
@MainActor
enum Chime {
    /// Soft, short system sound. "Tink" is about as understated as macOS ships.
    private static let soundName = NSSound.Name("Tink")

    static func play() {
        NSSound(named: soundName)?.play()
    }
}
