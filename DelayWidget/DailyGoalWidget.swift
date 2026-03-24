import WidgetKit
import SwiftUI

// MARK: - Timeline Provider

struct GoalProvider: TimelineProvider {
    func placeholder(in context: Context) -> GoalEntry {
        GoalEntry(date: .now, goals: Self.mockGoals)
    }

    func getSnapshot(in context: Context, completion: @escaping (GoalEntry) -> Void) {
        completion(GoalEntry(date: .now, goals: Self.mockGoals))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GoalEntry>) -> Void) {
        let entry = GoalEntry(date: .now, goals: Self.mockGoals)
        let midnight = Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: 1, to: .now)!
        )
        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }

    // Mock goals matching the app's RulesViewModel defaults
    // In production, read from shared App Group UserDefaults
    static let mockGoals: [WidgetGoal] = [
        WidgetGoal(title: "Go on a walk", isCompleted: true),
        WidgetGoal(title: "Go to the gym", isCompleted: false),
        WidgetGoal(title: "Finish my to-do list", isCompleted: false),
    ]
}

// MARK: - Models

struct WidgetGoal: Identifiable {
    let id = UUID()
    let title: String
    let isCompleted: Bool
}

struct GoalEntry: TimelineEntry {
    let date: Date
    let goals: [WidgetGoal]

    var completedCount: Int { goals.filter(\.isCompleted).count }
    var totalCount: Int { goals.count }
    var progress: Double {
        totalCount > 0 ? Double(completedCount) / Double(totalCount) : 0
    }
}

// MARK: - Widget Views

struct DailyGoalWidgetView: View {
    var entry: GoalEntry
    @Environment(\.widgetFamily) var family

    private let primary = Color(red: 0.302, green: 0.412, blue: 0.306)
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
            // Progress ring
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

            // Divider
            RoundedRectangle(cornerRadius: 1)
                .fill(textTertiary.opacity(0.2))
                .frame(width: 1)
                .padding(.vertical, 4)

            // Goals list
            VStack(alignment: .leading, spacing: 6) {
                ForEach(entry.goals.prefix(3)) { goal in
                    HStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .stroke(
                                    goal.isCompleted ? primary : textTertiary,
                                    lineWidth: 1.5
                                )
                                .frame(width: 16, height: 16)

                            if goal.isCompleted {
                                Circle()
                                    .fill(primary)
                                    .frame(width: 16, height: 16)

                                Image(systemName: "checkmark")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        }

                        Text(goal.title)
                            .font(.system(size: 13, weight: goal.isCompleted ? .regular : .medium))
                            .foregroundStyle(goal.isCompleted ? textTertiary : textPrimary)
                            .strikethrough(goal.isCompleted)
                            .lineLimit(1)
                    }
                }

                if entry.goals.count > 3 {
                    Text("+\(entry.goals.count - 3) more")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(textTertiary)
                }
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
    GoalEntry(date: .now, goals: GoalProvider.mockGoals)
}

#Preview(as: .systemMedium) {
    DailyGoalWidget()
} timeline: {
    GoalEntry(date: .now, goals: GoalProvider.mockGoals)
}
