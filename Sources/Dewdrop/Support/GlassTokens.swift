import SwiftUI

/// Shared visual constants so the Liquid Glass treatment stays consistent
/// across surfaces. Kept small on purpose — the aesthetic rule is restraint.
enum GlassTokens {
    /// Corner radius for the floating glass control panels.
    static let panelCornerRadius: CGFloat = 28
    /// Inner padding inside a glass panel.
    static let panelPadding: CGFloat = 40
    /// Max width of the break overlay panel so it stays centered and calm on
    /// large displays rather than stretching edge to edge.
    static let panelMaxWidth: CGFloat = 460
    /// Dim applied to the desktop behind the break overlay. Enough to focus
    /// attention without a jarring blackout.
    static let scrimOpacity: Double = 0.35
    /// Standard fade duration for overlay appear/disappear.
    static let fade: Double = 0.35
}
