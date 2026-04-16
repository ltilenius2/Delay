import SwiftUI

// MARK: - Variation 3: "The Success Receipt"
// After AI verification: sage gradient background, trophy illustration,
// photo proof card with sage-branded border, unlocked apps (no badges).

struct CameraMockupView3: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            // Sage gradient wash at top fading to off-white
            LinearGradient(
                colors: [
                    DelayTheme.Colors.accent.opacity(0.4),
                    DelayTheme.Colors.background
                ],
                startPoint: .top,
                endPoint: .center
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                Spacer().frame(height: 60)

                // AI verified badge — stronger opacity
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 14))
                    Text("AI Verified")
                        .font(.delaySubheadline)
                        .fontWeight(.semibold)
                }
                .foregroundStyle(DelayTheme.Colors.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(DelayTheme.Colors.primary.opacity(0.18))
                .clipShape(Capsule())

                Spacer().frame(height: 16)

                // Trophy illustration
                Image("trophy")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 64)
                    .opacity(0.7)

                Spacer().frame(height: 12)

                // Hero text — serif
                Text("Goal\ncomplete")
                    .font(.system(size: 36, weight: .bold, design: .serif))
                    .foregroundStyle(DelayTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 28)

                // Photo proof card — sage green border
                VStack(spacing: 0) {
                    // The gym photo in a card frame
                    ZStack(alignment: .topTrailing) {
                        Image("gym-mockup")
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))

                        // Sage green check overlay
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(DelayTheme.Colors.primary)
                            .shadow(color: .black.opacity(0.2), radius: 4, y: 2)
                            .padding(12)
                    }

                    // Card footer with goal + time
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Hit the gym")
                                .font(.delayHeadline)
                                .foregroundStyle(DelayTheme.Colors.textPrimary)

                            Text("Completed at 8:42 AM")
                                .font(.delayCaptionSmall)
                                .foregroundStyle(DelayTheme.Colors.textSecondary)
                        }

                        Spacer()

                        // Streak badge
                        VStack(spacing: 1) {
                            Text("7")
                                .font(.system(size: 28, weight: .bold, design: .serif))
                                .foregroundStyle(DelayTheme.Colors.primary)
                            Text("DAY STREAK")
                                .font(.system(size: 8, weight: .semibold))
                                .tracking(0.8)
                                .foregroundStyle(DelayTheme.Colors.textTertiary)
                        }
                    }
                    .padding(16)
                }
                .background(DelayTheme.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.medium)
                        .stroke(DelayTheme.Colors.primary.opacity(0.25), lineWidth: 1)
                )
                .padding(.horizontal, DelayTheme.Spacing.lg)

                Spacer().frame(height: 28)

                // Unlocked apps row — no badges
                VStack(spacing: 12) {
                    Text("UNLOCKED")
                        .font(.delayCardLabel)
                        .tracking(1.4)
                        .foregroundStyle(DelayTheme.Colors.primary.opacity(0.6))

                    HStack(spacing: 20) {
                        MockupUnlockedApp3(icon: "camera.fill", name: "Instagram", color: Color(hex: "E1306C"))
                        MockupUnlockedApp3(icon: "play.rectangle.fill", name: "TikTok", color: Color(hex: "2d2d2d"))
                        MockupUnlockedApp3(icon: "bubble.left.fill", name: "Twitter", color: Color(hex: "1DA1F2"))
                        MockupUnlockedApp3(icon: "play.fill", name: "YouTube", color: Color(hex: "FF0000"))
                    }
                }

                Spacer()

                // Done button
                Text("Done")
                    .delayPrimaryButton()
                    .padding(.horizontal, DelayTheme.Spacing.lg)
                    .padding(.bottom, DelayTheme.Spacing.lg)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden(true)
        .ignoresSafeArea()
        .onTapGesture(count: 2) { dismiss() }
    }
}

// MARK: - Helper — no badge overlay

private struct MockupUnlockedApp3: View {
    let icon: String
    let name: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 14)
                .fill(color.opacity(0.1))
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundStyle(color)
                )

            Text(name)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(DelayTheme.Colors.textSecondary)
        }
    }
}

#Preview {
    CameraMockupView3()
}
