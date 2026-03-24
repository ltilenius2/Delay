import SwiftUI

@Observable
@MainActor
final class HomeViewModel {
    var currentPage: Int = 0
    var blockState: BlockState = .unblocked
    var showMenu: Bool = false
    var dailyGoal: String = ""

    // Toast states
    var showBlockedToast: Bool = false
    var showSuccessToast: Bool = false

    // Streak popup — staggered animation phases
    var showStreakPopup: Bool = false
    var displayedStreak: Int = 6
    var flameAppeared: Bool = false
    var streakLabelVisible: Bool = false
    var streakSubtitleVisible: Bool = false
    let previousStreak: Int = 6
    let newStreak: Int = 7

    let screenTime: ScreenTimeEntry
    let pickups: [PickupData]
    let topApps: [AppUsage]
    let completedDates: Set<DateComponents>

    private let mockData = MockDataService()

    init() {
        screenTime = mockData.screenTimeToday()
        pickups = mockData.pickupsToday()
        topApps = mockData.topApps()
        completedDates = mockData.completedDates()
    }

    // MARK: - Block/Unlock State Machine

    var isBlocked: Bool {
        blockState == .blocked
    }

    var showCamera: Bool {
        blockState == .unlocking
    }

    var actionButtonTitle: String {
        switch blockState {
        case .unblocked: return "Start Focus"
        case .blocked: return "Unlock"
        default: return ""
        }
    }

    func toggleBlock() {
        withAnimation(.easeInOut(duration: 0.4)) {
            blockState = .blocked
            showBlockedToast = true
        }
        // Auto-dismiss toast after 2s
        Task {
            try? await Task.sleep(for: .seconds(2))
            withAnimation(.easeInOut(duration: 0.3)) {
                showBlockedToast = false
            }
        }
    }

    func beginUnlock() {
        blockState = .unlocking
    }

    func handlePhotoCapture() {
        // SLC: always approve — show streak popup then return to unblocked
        displayedStreak = previousStreak
        flameAppeared = false
        streakLabelVisible = false
        streakSubtitleVisible = false
        withAnimation(.easeInOut(duration: 0.3)) {
            blockState = .blocked // dismiss camera first
            showStreakPopup = true
        }
        // Choreographed reveal sequence
        Task {
            // Phase 1: Flame scales in (300ms after popup)
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                flameAppeared = true
            }
            // Phase 2: Number increments (600ms after popup)
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(.spring(response: 0.6, dampingFraction: 0.72)) {
                displayedStreak = newStreak
            }
            // Phase 3: "day streak" label fades in (900ms)
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(.easeOut(duration: 0.35)) {
                streakLabelVisible = true
            }
            // Phase 4: Subtitle fades in (1200ms)
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(.easeOut(duration: 0.4)) {
                streakSubtitleVisible = true
            }
        }
        // Auto-dismiss after 4s and return to unblocked
        Task {
            try? await Task.sleep(for: .seconds(4))
            withAnimation(.easeOut(duration: 0.25)) {
                showStreakPopup = false
                blockState = .unblocked
            }
        }
    }

    func cancelUnlock() {
        withAnimation(.easeInOut(duration: 0.3)) {
            blockState = .blocked
        }
    }
}
