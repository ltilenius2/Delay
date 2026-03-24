import SwiftUI

// MARK: - Mock Data Service
// Deterministic data for stable UI previews

struct MockDataService {

    func screenTimeToday() -> ScreenTimeEntry {
        ScreenTimeEntry(date: .now, totalMinutes: 263) // 4h 23m
    }

    func pickupsToday() -> [PickupData] {
        // Realistic pattern: peaks at morning, lunch, evening
        let counts = [
            0, 0, 0, 0, 0, 1,     // 12am-5am
            3, 5, 8, 4, 3, 6,     // 6am-11am
            9, 5, 3, 4, 6, 8,     // 12pm-5pm
            10, 7, 5, 3, 1, 0     // 6pm-11pm
        ]
        return counts.enumerated().map { hour, count in
            PickupData(hour: hour, count: count)
        }
    }

    func completedDates() -> Set<DateComponents> {
        let cal = Calendar.current
        let today = Date()
        // Mock streak: completed 7 of the last 10 days (skipping days 4 and 8 ago)
        let offsets = [0, 1, 2, 3, 5, 6, 9]
        return Set(offsets.compactMap { offset in
            guard let date = cal.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return cal.dateComponents([.year, .month, .day], from: date)
        })
    }

    func topApps() -> [AppUsage] {
        [
            AppUsage(appName: "Instagram", iconName: "camera.fill", minutes: 65, color: Color(hex: "E1306C")),
            AppUsage(appName: "TikTok", iconName: "play.rectangle.fill", minutes: 48, color: Color(hex: "010101")),
            AppUsage(appName: "Safari", iconName: "safari.fill", minutes: 35, color: Color(hex: "276EF1")),
            AppUsage(appName: "YouTube", iconName: "play.circle.fill", minutes: 28, color: Color(hex: "FF0000")),
            AppUsage(appName: "Messages", iconName: "message.fill", minutes: 18, color: Color(hex: "05A357")),
        ]
    }
}
