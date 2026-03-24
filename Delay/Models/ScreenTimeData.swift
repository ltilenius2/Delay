import SwiftUI

// MARK: - Screen Time Models

struct ScreenTimeEntry: Identifiable {
    let id = UUID()
    let date: Date
    let totalMinutes: Int

    var hours: Int { totalMinutes / 60 }
    var minutes: Int { totalMinutes % 60 }

    var formatted: String {
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
}

struct AppUsage: Identifiable {
    let id = UUID()
    let appName: String
    let iconName: String // SF Symbol
    let minutes: Int
    let color: Color
}

struct PickupData: Identifiable {
    let id = UUID()
    let hour: Int // 0-23
    let count: Int
}
