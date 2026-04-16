import WidgetKit
import SwiftUI

// MARK: - Shared Constants

private let appGroupId = "group.com.delay.app"

// MARK: - Timeline Provider

struct TimeSavedProvider: TimelineProvider {
    func placeholder(in context: Context) -> TimeSavedEntry {
        TimeSavedEntry(date: .now, minutesSaved: 47)
    }

    func getSnapshot(in context: Context, completion: @escaping (TimeSavedEntry) -> Void) {
        completion(TimeSavedEntry(date: .now, minutesSaved: currentMinutesSaved()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TimeSavedEntry>) -> Void) {
        let entry = TimeSavedEntry(date: .now, minutesSaved: currentMinutesSaved())
        let midnight = Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: 1, to: .now)!
        )
        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }

    private func currentMinutesSaved() -> Int {
        let defaults = UserDefaults(suiteName: appGroupId)
        return defaults?.integer(forKey: "shared.minutesSavedToday") ?? 0
    }
}

// MARK: - Timeline Entry

struct TimeSavedEntry: TimelineEntry {
    let date: Date
    let minutesSaved: Int

    var formatted: String {
        let h = minutesSaved / 60
        let m = minutesSaved % 60
        return h > 0 ? "\(h)h \(m)m" : "\(m)m"
    }
}

// MARK: - Widget Views

struct TimeSavedWidgetView: View {
    var entry: TimeSavedEntry
    @Environment(\.widgetFamily) var family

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

    // MARK: - Small

    private var smallWidget: some View {
        VStack(spacing: 8) {
            Image("piggybank")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 52, height: 52)

            VStack(spacing: 2) {
                Text(entry.formatted)
                    .font(.system(size: 28, weight: .bold, design: .serif))
                    .foregroundStyle(textPrimary)
                    .monospacedDigit()

                Text("TIME SAVED")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(textTertiary)
                    .tracking(1.2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(background, for: .widget)
    }

    // MARK: - Medium

    private var mediumWidget: some View {
        HStack(spacing: 16) {
            Image("piggybank")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(entry.formatted)
                        .font(.system(size: 36, weight: .bold, design: .serif))
                        .foregroundStyle(textPrimary)
                        .monospacedDigit()

                    Text("saved")
                        .font(.system(size: 17, weight: .semibold, design: .serif))
                        .foregroundStyle(textTertiary)
                }

                Text("Screen time saved today")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(textTertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(background, for: .widget)
    }
}

// MARK: - Widget Configuration

struct TimeSavedWidget: Widget {
    let kind: String = "TimeSavedWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TimeSavedProvider()) { entry in
            TimeSavedWidgetView(entry: entry)
        }
        .configurationDisplayName("Time Saved")
        .description("See how much screen time you've saved today.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    TimeSavedWidget()
} timeline: {
    TimeSavedEntry(date: .now, minutesSaved: 47)
}

#Preview(as: .systemMedium) {
    TimeSavedWidget()
} timeline: {
    TimeSavedEntry(date: .now, minutesSaved: 47)
}
