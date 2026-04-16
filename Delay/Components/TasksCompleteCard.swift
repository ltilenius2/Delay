import SwiftUI

struct DailyFocusEntry: Identifiable {
    let id = UUID()
    let label: String
    let count: Int
}

struct TasksCompleteCard: View {
    let focusesToday: Int
    let focusesThisWeek: Int
    let dailyFocuses: [DailyFocusEntry]
    @State private var barsAppeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            // Top label
            Text("FOCUSES")
                .font(.delayCardLabel)
                .foregroundStyle(DelayTheme.Colors.textSecondary)
                .tracking(1.4)
                .frame(maxWidth: .infinity)

            Spacer()

            Text("\(focusesToday)")
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)
                .monospacedDigit()

            Spacer().frame(height: 8)

            // Weekly total subtitle
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .font(.delaySubheadline)
                    .fontWeight(.bold)
                Text("\(focusesThisWeek) this week")
                    .font(.delaySubheadline)
                    .fontWeight(.medium)
            }
            .foregroundStyle(DelayTheme.Colors.success)

            Spacer().frame(height: 20)

            // Bar chart of daily focus sessions
            focusChart

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            if !reduceMotion {
                withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
                    barsAppeared = true
                }
            } else {
                barsAppeared = true
            }
        }
    }

    // MARK: - Focus Bar Chart

    private var focusChart: some View {
        let maxVal = dailyFocuses.map(\.count).max() ?? 1
        return VStack(spacing: 6) {
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array(dailyFocuses.enumerated()), id: \.element.id) { index, entry in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                index == dailyFocuses.count - 1
                                    ? DelayTheme.Colors.primary
                                    : DelayTheme.Colors.primary.opacity(0.35)
                            )
                            .frame(
                                height: barsAppeared
                                    ? max(CGFloat(entry.count) / CGFloat(maxVal) * 80, 4)
                                    : 4
                            )
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 84)

            HStack(spacing: 6) {
                ForEach(dailyFocuses) { entry in
                    Text(entry.label)
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .foregroundStyle(DelayTheme.Colors.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, 4)
    }
}

#Preview {
    TasksCompleteCard(
        focusesToday: 3,
        focusesThisWeek: 12,
        dailyFocuses: [
            DailyFocusEntry(label: "Mon", count: 2),
            DailyFocusEntry(label: "Tue", count: 3),
            DailyFocusEntry(label: "Wed", count: 1),
            DailyFocusEntry(label: "Thu", count: 4),
            DailyFocusEntry(label: "Fri", count: 2),
            DailyFocusEntry(label: "Sat", count: 1),
            DailyFocusEntry(label: "Sun", count: 3),
        ]
    )
    .delayCard()
    .padding()
}
