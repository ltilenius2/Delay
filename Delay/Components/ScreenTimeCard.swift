import SwiftUI

struct ScreenTimeCard: View {
    let entry: ScreenTimeEntry
    @State private var isFloating = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var trendLabel: String {
        if entry.totalMinutes == 0 { return "No sessions yet" }
        if entry.totalMinutes < 30 { return "Getting started" }
        if entry.totalMinutes < 60 { return "Good focus" }
        return "Deep focus"
    }

    private var trendIcon: String {
        entry.totalMinutes >= 30 ? "arrow.up.right" : "sparkles"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top label
            HStack(spacing: 8) {
                Text("FOCUS TIME")
                    .font(.delayCardLabel)
                    .foregroundStyle(DelayTheme.Colors.textSecondary)
                    .tracking(1.4)

                Text("Today")
                    .font(.delayCaptionSmall)
                    .fontWeight(.semibold)
                    .foregroundStyle(DelayTheme.Colors.backgroundGradient)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(DelayTheme.Colors.backgroundGradient.opacity(0.12))
                    )
            }
            .frame(maxWidth: .infinity)

            Spacer()

            // Content
            Image("investment")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 180)
                .offset(y: isFloating ? -2 : 2)
                .animation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true), value: isFloating)
                .onAppear { if !reduceMotion { isFloating = true } }

            Spacer().frame(height: 16)

            Text(entry.totalMinutes == 0 ? "0m" : entry.formatted)
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)
                .monospacedDigit()

            Spacer().frame(height: 8)

            // Trend badge
            HStack(spacing: 6) {
                Image(systemName: trendIcon)
                    .font(.delaySubheadline)
                    .fontWeight(.bold)
                Text(trendLabel)
                    .font(.delaySubheadline)
                    .fontWeight(.medium)
            }
            .foregroundStyle(DelayTheme.Colors.backgroundGradient)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ScreenTimeCard(entry: ScreenTimeEntry(date: .now, totalMinutes: 263))
        .delayCard()
        .padding()
}
