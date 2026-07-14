import SwiftUI

/// The content shown when an enforced reminder takes over the screen.
///
/// Liquid Glass discipline: the desktop is dimmed by a plain scrim (content
/// layer, no glass), and a single glass control panel floats above it holding
/// the reminder and its actions. One dominant glass layer, content kept clean
/// and legible.
struct BreakOverlayView: View {
    let reminder: Reminder
    let onDismiss: () -> Void

    @State private var appeared = false

    var body: some View {
        ZStack {
            // Content layer: dim scrim over the desktop. No glass here.
            Color.black
                .opacity(appeared ? GlassTokens.scrimOpacity : 0)
                .ignoresSafeArea()

            // Control layer: the one glass panel.
            VStack(spacing: 20) {
                Image(systemName: reminder.kind.systemImage)
                    .font(.system(size: 52, weight: .light))
                    .foregroundStyle(.tint)

                VStack(spacing: 8) {
                    Text(reminder.title)
                        .font(.largeTitle.weight(.semibold))
                        .multilineTextAlignment(.center)
                    Text(reminder.message)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 12) {
                    Button("Skip", action: onDismiss)
                        .keyboardShortcut(.cancelAction) // Esc
                    Button("Done", action: onDismiss)
                        .keyboardShortcut(.defaultAction) // Return
                        .buttonStyle(.borderedProminent)
                }
                .controlSize(.large)
            }
            .padding(GlassTokens.panelPadding)
            .frame(maxWidth: GlassTokens.panelMaxWidth)
            .glassEffect(.regular, in: .rect(cornerRadius: GlassTokens.panelCornerRadius))
            .scaleEffect(appeared ? 1 : 0.96)
            .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: GlassTokens.fade)) { appeared = true }
        }
    }
}
