import SwiftUI

struct ScreenTimeSavedCard: View {
    let minutesSaved: Int
    @State private var isFloating = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var hoursFormatted: String {
        let h = minutesSaved / 60
        let m = minutesSaved % 60
        return h > 0 ? "\(h)h \(m)m" : "\(m)m"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top label
            Text("TIME SAVED")
                .font(.delayCardLabel)
                .foregroundStyle(DelayTheme.Colors.textSecondary)
                .tracking(1.4)
                .frame(maxWidth: .infinity)

            Spacer()

            // Piggy bank illustration
            Image("piggybank")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 140)
                .offset(y: isFloating ? -2 : 2)
                .animation(
                    .easeInOut(duration: 3.0).repeatForever(autoreverses: true),
                    value: isFloating
                )
                .onAppear { if !reduceMotion { isFloating = true } }

            Spacer().frame(height: 16)

            Text(hoursFormatted)
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)
                .monospacedDigit()

            Spacer().frame(height: 8)

            // Trend badge
            HStack(spacing: 6) {
                Image(systemName: "arrow.up.right")
                    .font(.delaySubheadline)
                    .fontWeight(.bold)
                Text("This week")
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
    ScreenTimeSavedCard(minutesSaved: 47)
        .delayCard()
        .padding()
}
