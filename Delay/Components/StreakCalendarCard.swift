import SwiftUI

struct StreakCalendarCard: View {
    let completedDates: Set<DateComponents>
    @State private var isFloating = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let calendar = Calendar.current
    private let today = Date()

    /// The last 7 days ending at today
    private var last7Days: [Date] {
        (0..<7).reversed().map { offset in
            calendar.date(byAdding: .day, value: -offset, to: today)!
        }
    }

    private var currentStreak: Int {
        var streak = 0
        var date = today
        while true {
            let comps = calendar.dateComponents([.year, .month, .day], from: date)
            if completedDates.contains(comps) {
                streak += 1
                date = calendar.date(byAdding: .day, value: -1, to: date)!
            } else {
                break
            }
        }
        return streak
    }

    private static let dayOfWeekFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f
    }()

    private static let dayNumberFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f
    }()

    var body: some View {
        VStack(spacing: 0) {
            // Top label
            Text("STREAK")
                .font(.delayCardLabel)
                .foregroundStyle(DelayTheme.Colors.textSecondary)
                .tracking(1.4)
                .frame(maxWidth: .infinity)

            Spacer()

            // Content
            Image("achievement")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 140)
                .offset(y: isFloating ? -2 : 2)
                .animation(.easeInOut(duration: 3.5).repeatForever(autoreverses: true), value: isFloating)
                .onAppear { if !reduceMotion { isFloating = true } }

            Spacer().frame(height: 12)

            Text("\(currentStreak) day streak")
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)

            Spacer().frame(height: 8)

            // Trend badge
            HStack(spacing: 6) {
                Image(systemName: "arrow.up.right")
                    .font(.delaySubheadline)
                    .fontWeight(.bold)
                Text("Above average")
                    .font(.delaySubheadline)
                    .fontWeight(.medium)
            }
            .foregroundStyle(DelayTheme.Colors.success)

            Spacer().frame(height: 16)

            // 7-day strip
            HStack(spacing: 6) {
                ForEach(last7Days, id: \.self) { date in
                    let comps = calendar.dateComponents([.year, .month, .day], from: date)
                    let isCompleted = completedDates.contains(comps)
                    let isToday = calendar.isDateInToday(date)

                    VStack(spacing: 6) {
                        Text(Self.dayOfWeekFormatter.string(from: date).uppercased())
                            .font(.delayCaptionSmall)
                            .foregroundStyle(DelayTheme.Colors.textTertiary)

                        ZStack {
                            if isCompleted {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(DelayTheme.Colors.success)
                            } else if isToday {
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(DelayTheme.Colors.primary, lineWidth: 1.5)
                            } else {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(DelayTheme.Colors.background)
                            }

                            Text(Self.dayNumberFormatter.string(from: date))
                                .font(.delaySubheadline)
                                .fontWeight(isToday ? .semibold : .regular)
                                .foregroundStyle(
                                    isCompleted ? .white : DelayTheme.Colors.textSecondary
                                )
                        }
                        .frame(height: 40)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    let cal = Calendar.current
    let today = Date()
    // Mock: completed the last 5 days
    let completed: Set<DateComponents> = Set((0..<5).map { offset in
        cal.dateComponents([.year, .month, .day],
                           from: cal.date(byAdding: .day, value: -offset, to: today)!)
    })

    StreakCalendarCard(completedDates: completed)
        .delayCard()
        .padding()
}
