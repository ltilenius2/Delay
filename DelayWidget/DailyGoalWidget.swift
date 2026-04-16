import WidgetKit
import SwiftUI

// MARK: - Shared Constants

private let appGroupId = "group.com.delay.app"

// MARK: - Timeline Provider

struct GoalProvider: TimelineProvider {
    func placeholder(in context: Context) -> GoalEntry {
        GoalEntry(date: .now, completedCount: 1, totalCount: 3)
    }

    func getSnapshot(in context: Context, completion: @escaping (GoalEntry) -> Void) {
        let data = loadGoalData()
        completion(GoalEntry(date: .now, completedCount: data.completed, totalCount: data.total))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GoalEntry>) -> Void) {
        let data = loadGoalData()
        let entry = GoalEntry(date: .now, completedCount: data.completed, totalCount: data.total)
        let midnight = Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: 1, to: .now)!
        )
        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }

    private func loadGoalData() -> (completed: Int, total: Int) {
        let defaults = UserDefaults(suiteName: appGroupId)
        let completed = defaults?.integer(forKey: "shared.focusesToday") ?? 0
        let total = max(completed, 3) // Minimum 3 goals
        return (completed, total)
    }
}

// MARK: - Models

struct GoalEntry: TimelineEntry {
    let date: Date
    let completedCount: Int
    let totalCount: Int

    var progress: Double {
        totalCount > 0 ? Double(completedCount) / Double(totalCount) : 0
    }
}

// MARK: - Widget Views

struct DailyGoalWidgetView: View {
    var entry: GoalEntry
    @Environment(\.widgetFamily) var family

    private let primary = Color(red: 0.102, green: 0.102, blue: 0.102)
    private let background = Color(red: 0.98, green: 0.98, blue: 0.976)
    private let textPrimary = Color(red: 0.176, green: 0.176, blue: 0.176)
    private let textSecondary = Color(red: 0.533, green: 0.533, blue: 0.533)
    private let textTertiary = Color(red: 0.69, green: 0.69, blue: 0.682)

    var body: some View {
        switch family {
        case .systemSmall:
            smallWidget
        case .systemMedium:
            mediumWidget
        default:
            smallWidget
        }
    }

    // MARK: - Small

    private var smallWidget: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(textTertiary.opacity(0.2), lineWidth: 5)
                    .frame(width: 56, height: 56)

                Circle()
                    .trim(from: 0, to: entry.progress)
                    .stroke(primary, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 0) {
                    Text("\(entry.completedCount)")
                        .font(.system(size: 20, weight: .bold, design: .serif))
                        .foregroundStyle(textPrimary)
                    Text("/\(entry.totalCount)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(textTertiary)
                }
            }

            VStack(spacing: 2) {
                Text("Daily Goals")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(textPrimary)

                Text(entry.completedCount == entry.totalCount ? "All done!" : "Keep going")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(textTertiary)
                    .tracking(0.5)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(background, for: .widget)
    }

    // MARK: - Medium

    private var mediumWidget: some View {
        HStack(spacing: 16) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .stroke(textTertiary.opacity(0.2), lineWidth: 5)
                        .frame(width: 52, height: 52)

                    Circle()
                        .trim(from: 0, to: entry.progress)
                        .stroke(primary, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .frame(width: 52, height: 52)
                        .rotationEffect(.degrees(-90))

                    Text("\(entry.completedCount)/\(entry.totalCount)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(textPrimary)
                }

                Text("GOALS")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(textTertiary)
                    .tracking(1.2)
            }
            .frame(width: 60)

            RoundedRectangle(cornerRadius: 1)
                .fill(textTertiary.opacity(0.2))
                .frame(width: 1)
                .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 8) {
                Text(entry.completedCount == entry.totalCount
                     ? "All goals completed!"
                     : "\(entry.totalCount - entry.completedCount) goals remaining")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(textPrimary)

                Text("Stay focused today")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(textTertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(background, for: .widget)
    }
}

// MARK: - Widget Configuration

struct DailyGoalWidget: Widget {
    let kind: String = "DailyGoalWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GoalProvider()) { entry in
            DailyGoalWidgetView(entry: entry)
        }
        .configurationDisplayName("Daily Goals")
        .description("Track your daily goals at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    DailyGoalWidget()
} timeline: {
    GoalEntry(date: .now, completedCount: 1, totalCount: 3)
}

#Preview(as: .systemMedium) {
    DailyGoalWidget()
} timeline: {
    GoalEntry(date: .now, completedCount: 2, totalCount: 3)
}
