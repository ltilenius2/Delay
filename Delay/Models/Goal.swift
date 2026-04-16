import SwiftUI

// MARK: - App Category (mirrors Apple Screen Time)

enum AppCategory: String, CaseIterable, Identifiable, Hashable, Codable {
    case social = "Social"
    case entertainment = "Entertainment"
    case games = "Games"
    case productivity = "Productivity"
    case education = "Education"
    case healthFitness = "Health & Fitness"
    case shopping = "Shopping"
    case news = "News"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .social: return "person.2.fill"
        case .entertainment: return "play.tv.fill"
        case .games: return "gamecontroller.fill"
        case .productivity: return "briefcase.fill"
        case .education: return "book.fill"
        case .healthFitness: return "heart.fill"
        case .shopping: return "bag.fill"
        case .news: return "newspaper.fill"
        case .other: return "square.grid.2x2.fill"
        }
    }

    var color: Color {
        switch self {
        case .social: return .blue
        case .entertainment: return .purple
        case .games: return .green
        case .productivity: return .orange
        case .education: return .cyan
        case .healthFitness: return .red
        case .shopping: return .pink
        case .news: return .yellow
        case .other: return .gray
        }
    }
}

// MARK: - Block Intensity

enum BlockIntensity: String, CaseIterable, Identifiable, Hashable, Codable {
    case nudge = "Nudge"
    case delay5s = "5s delay"
    case delay15s = "15s delay"
    case delay30s = "30s delay"
    case fullBlock = "Full block"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .nudge: return "Tap to dismiss and continue"
        case .delay5s: return "Wait 5 seconds to unlock"
        case .delay15s: return "Wait 15 seconds to unlock"
        case .delay30s: return "Wait 30 seconds to unlock"
        case .fullBlock: return "App is completely blocked"
        }
    }

    var icon: String {
        switch self {
        case .nudge: return "hand.tap"
        case .delay5s: return "clock"
        case .delay15s: return "clock.badge"
        case .delay30s: return "clock.fill"
        case .fullBlock: return "lock.fill"
        }
    }
}

// MARK: - Rule

struct Rule: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var category: AppCategory
    var minuteLimit: Int
    var intensity: BlockIntensity
    var isEnabled: Bool

    init(
        id: UUID = UUID(),
        name: String,
        category: AppCategory,
        minuteLimit: Int,
        intensity: BlockIntensity,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.minuteLimit = minuteLimit
        self.intensity = intensity
        self.isEnabled = isEnabled
    }

    var formattedTime: String {
        if minuteLimit >= 60 {
            let hrs = minuteLimit / 60
            let mins = minuteLimit % 60
            if mins == 0 { return "\(hrs)h" }
            return "\(hrs)h \(mins)m"
        }
        return "\(minuteLimit)m"
    }
}
