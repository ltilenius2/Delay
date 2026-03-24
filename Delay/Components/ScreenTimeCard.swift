import SwiftUI

struct ScreenTimeCard: View {
    let entry: ScreenTimeEntry
    @State private var isFloating = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            // Top label
            Text("SCREEN TIME")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(DelayTheme.Colors.textSecondary)
                .tracking(1.4)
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

            Text(entry.formatted)
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)
                .monospacedDigit()

            Spacer().frame(height: 8)

            // Trend badge
            HStack(spacing: 6) {
                Image(systemName: "arrow.down.right")
                    .font(.system(size: 14, weight: .bold))
                Text("Below average")
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundStyle(DelayTheme.Colors.success)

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
