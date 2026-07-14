import SwiftUI

/// The content shown when an enforced reminder takes over the screen.
///
/// Liquid Glass discipline: the desktop is dimmed by a plain gradient scrim
/// (content layer, no glass), and a single glass panel floats above it holding
/// the reminder and its actions. One dominant glass layer; everything inside is
/// clean, legible content. Restraint over decoration.
struct BreakOverlayView: View {
    let reminder: Reminder
    let onDismiss: () -> Void

    @State private var appeared = false

    var body: some View {
        ZStack {
            // Content layer: a soft vertical dim over the desktop. No glass.
            LinearGradient(
                colors: [.black.opacity(0.30), .black.opacity(0.48)],
                startPoint: .top,
                endPoint: .bottom
            )
            .opacity(appeared ? 1 : 0)
            .ignoresSafeArea()

            // Control layer: the one glass panel.
            VStack(spacing: 24) {
                Image(systemName: reminder.systemImage)
                    .font(.system(size: 60, weight: .thin))
                    .foregroundStyle(.tint)
                    .symbolRenderingMode(.hierarchical)

                VStack(spacing: 10) {
                    Text(reminder.title)
                        .font(.system(size: 30, weight: .semibold, design: .rounded))
                        .multilineTextAlignment(.center)
                    if !reminder.message.isEmpty {
                        Text(reminder.message)
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }

                HStack(spacing: 14) {
                    Button("Skip", action: onDismiss)
                        .keyboardShortcut(.cancelAction) // Esc
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)

                    Button("Done", action: onDismiss)
                        .keyboardShortcut(.defaultAction) // Return
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 56)
            .padding(.vertical, 48)
            .frame(maxWidth: GlassTokens.panelMaxWidth)
            .glassEffect(.regular, in: .rect(cornerRadius: GlassTokens.panelCornerRadius))
            .shadow(color: .black.opacity(0.25), radius: 30, y: 12)
            .scaleEffect(appeared ? 1 : 0.94)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 8)
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                appeared = true
            }
        }
    }
}
