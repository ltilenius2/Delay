import WidgetKit
import SwiftUI

// MARK: - Shared Constants

private let appGroupId = "group.com.delay.app"

// MARK: - Timeline Provider

struct StreakProvider: TimelineProvider {
    func placeholder(in context: Context) -> StreakEntry {
        StreakEntry(date: .now, streak: 7)
    }

    func getSnapshot(in context: Context, completion: @escaping (StreakEntry) -> Void) {
        completion(StreakEntry(date: .now, streak: currentStreak()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StreakEntry>) -> Void) {
        let entry = StreakEntry(date: .now, streak: currentStreak())
        let midnight = Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: 1, to: .now)!)
        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }

    private func currentStreak() -> Int {
        let defaults = UserDefaults(suiteName: appGroupId)
        return defaults?.integer(forKey: "shared.currentStreak") ?? 0
    }
}

// MARK: - Timeline Entry

struct StreakEntry: TimelineEntry {
    let date: Date
    let streak: Int
}

// MARK: - Widget Views

struct DelayWidgetEntryView: View {
    var entry: StreakEntry
    @Environment(\.widgetFamily) var family

    // Delay theme colors
    private let primary = Color(red: 0.102, green: 0.102, blue: 0.102)
    private let background = Color(red: 0.98, green: 0.98, blue: 0.976)
    private let textPrimary = Color(red: 0.176, green: 0.176, blue: 0.176)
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

    private var smallWidget: some View {
        VStack(spacing: 8) {
            Image("streakFlame")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 48, height: 48)

            VStack(spacing: 2) {
                Text("\(entry.streak)")
                    .font(.system(size: 36, weight: .bold, design: .serif))
                    .foregroundStyle(textPrimary)

                Text("DAY STREAK")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(textTertiary)
                    .tracking(1.2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(background, for: .widget)
    }

    private var mediumWidget: some View {
        HStack(spacing: 16) {
            Image("streakFlame")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(entry.streak)")
                        .font(.system(size: 40, weight: .bold, design: .serif))
                        .foregroundStyle(textPrimary)

                    Text("day streak")
                        .font(.system(size: 17, weight: .semibold, design: .serif))
                        .foregroundStyle(textTertiary)
                }

                Text("Keep it going! Stay focused.")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(textTertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(background, for: .widget)
    }
}

// MARK: - Widget Configuration

struct DelayStreakWidget: Widget {
    let kind: String = "DelayStreakWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: StreakProvider()) { entry in
            DelayWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Focus Streak")
        .description("Track your daily focus streak.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    DelayStreakWidget()
} timeline: {
    StreakEntry(date: .now, streak: 4)
    StreakEntry(date: .now, streak: 7)
}
