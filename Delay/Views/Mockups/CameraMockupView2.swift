import SwiftUI

// MARK: - Variation 2: "The Lock Screen"
// Sage green overlay with timer, blocked apps (no lock icons), and
// the headache illustration blended in to convey the blocked state.

struct CameraMockupView2: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            // Solid sage green background
            DelayTheme.Colors.primary
                .ignoresSafeArea()

            // Subtle illustration blended into background
            Image("headache")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 220)
                .colorInvert()
                .opacity(0.08)
                .offset(y: -40)

            // Content
            VStack(spacing: 0) {

                Spacer().frame(height: 80)

                // Timer label
                Text("TIME FOCUSED")
                    .font(.delaySubheadline)
                    .tracking(1.4)
                    .foregroundStyle(DelayTheme.Colors.accent.opacity(0.7))

                Spacer().frame(height: 8)

                // Big serif timer
                Text("1:24:03")
                    .font(.system(size: 64, weight: .bold, design: .serif))
                    .foregroundStyle(.white)
                    .monospacedDigit()

                Spacer().frame(height: 12)

                // Goal text
                Text("Hit the gym")
                    .font(.delayBody)
                    .foregroundStyle(.white.opacity(0.7))

                Spacer().frame(height: 40)

                // Blocked apps card — no lock icons
                VStack(spacing: 16) {
                    Text("BLOCKED")
                        .font(.delayCardLabel)
                        .tracking(1.4)
                        .foregroundStyle(DelayTheme.Colors.accent.opacity(0.6))

                    HStack(spacing: 20) {
                        MockupBlockedApp2(icon: "camera.fill", name: "Instagram", color: Color(hex: "E1306C"))
                        MockupBlockedApp2(icon: "play.rectangle.fill", name: "TikTok", color: .white)
                        MockupBlockedApp2(icon: "bubble.left.fill", name: "Twitter", color: Color(hex: "1DA1F2"))
                        MockupBlockedApp2(icon: "play.fill", name: "YouTube", color: Color(hex: "FF0000"))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
                .background(DelayTheme.Colors.accent.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.medium)
                        .stroke(.white.opacity(0.15), lineWidth: 1)
                )
                .padding(.horizontal, DelayTheme.Spacing.lg)

                Spacer()

                // Photo unlock hint
                HStack(spacing: 8) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 14))
                    Text("Snap a photo of your workout to unlock")
                        .font(.delayFootnote)
                }
                .foregroundStyle(.white.opacity(0.5))
                .padding(.bottom, 16)

                // Unlock button
                Text("Unlock")
                    .font(.delayHeadline)
                    .foregroundStyle(DelayTheme.Colors.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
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

// MARK: - Helper — no lock overlay

private struct MockupBlockedApp2: View {
    let icon: String
    let name: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 14)
                .fill(.white.opacity(0.1))
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundStyle(color.opacity(0.35))
                )

            Text(name)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
        }
    }
}

#Preview {
    CameraMockupView2()
}
