import SwiftUI

/// Main configuration window.
///
/// Shell stage: demonstrates the Liquid Glass discipline — a clean, legible
/// content layer with glass reserved for the floating control chrome. The real
/// configuration UI (per-reminder content, cadence, interruption model, sound,
/// system behavior) is built out in a later step.
struct MainWindowView: View {
    var body: some View {
        ZStack {
            // Content layer — kept clean and legible; no glass here.
            VStack(spacing: 8) {
                Image(systemName: "drop.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.tint)
                Text("Dewdrop")
                    .font(.largeTitle.weight(.semibold))
                Text("Hydrate · Blink · Stand")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            // Control layer — Liquid Glass belongs here, floating above content.
            VStack {
                Spacer()
                Text("Configuration coming soon")
                    .font(.callout)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .glassEffect(.regular, in: .capsule)
                    .padding(.bottom, 28)
            }
        }
        .frame(minWidth: 520, minHeight: 380)
    }
}
