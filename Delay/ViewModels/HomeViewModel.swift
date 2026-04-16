import SwiftUI
import FamilyControls

@Observable
@MainActor
final class HomeViewModel {
    var currentPage: Int = 0
    var blockState: BlockState = .unblocked
    var showMenu: Bool = false
    var showNewRuleSheet: Bool = false
    var dailyGoal: String = ""

    // Focus flow
    var showFocusFlow: Bool = false
    var focusFlowPhase: FocusFlowPhase = .goalEntry
    var focusStartDate: Date?

    // Streak animation — staggered phases
    var displayedStreak: Int = 0
    var flameAppeared: Bool = false
    var streakLabelVisible: Bool = false
    var streakSubtitleVisible: Bool = false
    var previousStreak: Int = 0
    var newStreak: Int = 0

    var screenTime: ScreenTimeEntry
    var completedDates: Set<DateComponents>

    /// Minutes saved today from verified focus sessions
    var minutesSavedToday: Int

    /// Focus sessions
    var focusesToday: Int = 0
    var focusesThisWeek: Int = 0

    /// Daily focus session history for the bar chart (last 7 days)
    var dailyFocusHistory: [DailyFocusEntry] = {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        let calendar = Calendar.current
        return (-6...0).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: .now)!
            let label = formatter.string(from: date)
            return DailyFocusEntry(label: label, count: 0)
        }
    }()

    /// Rules for screen time management — loaded from Supabase
    var rules: [Rule] = []

    // Photo verification
    var isVerifying: Bool = false
    var verificationError: String?

    // Tier enforcement (driven by RevenueCat)
    var userTier: String = "free"
    var verificationsRemaining: Int = 3
    var showUpgradePrompt: Bool = false
    var showPaywall: Bool = false

    // Active focus session tracking
    private var currentSessionId: UUID?

    private let persistence = PersistenceService.shared

    init() {
        // Load cached widget data as initial values
        let cachedMinutes = persistence.minutesSavedToday
        screenTime = ScreenTimeEntry(date: .now, totalMinutes: cachedMinutes)
        completedDates = []
        minutesSavedToday = cachedMinutes
        focusesToday = persistence.focusesToday

        // Load cached tier
        userTier = persistence.cachedTier
        displayedStreak = persistence.currentStreak
    }

    // MARK: - Data Loading

    func loadData() async {
        await loadRules()
        await loadStreakData()
        await loadTierData()
        await loadSessionData()
    }

    private func loadRules() async {
        guard SupabaseService.shared.isAuthenticated else { return }
        do {
            rules = try await RulesService.shared.fetchRules()
        } catch {
            // Fall back to empty rules if fetch fails
        }
    }

    private func loadStreakData() async {
        guard SupabaseService.shared.isAuthenticated else { return }
        do {
            let streak = try await SessionService.shared.fetchStreak()
            displayedStreak = streak.currentStreak
            previousStreak = streak.currentStreak
            persistence.currentStreak = streak.currentStreak
        } catch {
            // Use cached streak
        }
    }

    private func loadSessionData() async {
        guard SupabaseService.shared.isAuthenticated else { return }
        let session = SessionService.shared
        do {
            async let minutesFetch = session.fetchMinutesSavedToday()
            async let focusTodayFetch = session.fetchFocusesToday()
            async let focusWeekFetch = session.fetchFocusesThisWeek()
            async let datesFetch = session.fetchCompletedDates()
            async let historyFetch = session.fetchDailyFocusHistory()

            let (minutes, today, week, dates, history) = try await (
                minutesFetch, focusTodayFetch, focusWeekFetch, datesFetch, historyFetch
            )

            minutesSavedToday = minutes
            focusesToday = today
            focusesThisWeek = week
            completedDates = dates
            dailyFocusHistory = history
            screenTime = ScreenTimeEntry(date: .now, totalMinutes: minutes)

            // Update cached values for widgets
            persistence.minutesSavedToday = minutes
            persistence.focusesToday = today
        } catch {
            // Use cached/default values on failure
        }
    }

    private func loadTierData() async {
        let subscription = SubscriptionService.shared

        // RevenueCat is the source of truth for tier
        await subscription.refreshCustomerInfo()
        userTier = subscription.isProUser ? "pro" : "free"

        if userTier == "free" {
            guard SupabaseService.shared.isAuthenticated else { return }
            do {
                let count = try await SessionService.shared.fetchVerificationsThisMonth()
                verificationsRemaining = max(0, 3 - count)
            } catch {
                // Use default
            }
        } else {
            verificationsRemaining = .max
        }
    }

    // MARK: - Rules

    func addRule(_ rule: Rule, selection: FamilyActivitySelection) {
        // TODO: Re-enable tier gate when ready to enforce subscriptions
        // if userTier == "free" {
        //     showPaywall = true
        //     return
        // }

        HapticService.notification(.success)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            rules.append(rule)
        }

        // Save Screen Time selection and apply shield
        let screenTime = ScreenTimeService.shared
        screenTime.saveSelection(selection, for: rule.id)
        if rule.isEnabled {
            screenTime.applyRule(rule)
        }

        Task {
            do {
                try await RulesService.shared.createRule(rule)
            } catch {
                // Rollback on failure
                screenTime.deleteRuleData(for: rule.id)
                withAnimation {
                    rules.removeAll { $0.id == rule.id }
                }
            }
        }
    }

    func toggleRule(_ rule: Rule) {
        guard let index = rules.firstIndex(where: { $0.id == rule.id }) else { return }
        HapticService.impact(.light)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            rules[index].isEnabled.toggle()
        }

        let screenTime = ScreenTimeService.shared
        if rules[index].isEnabled {
            screenTime.applyRule(rules[index])
        } else {
            screenTime.unapplyRule(rules[index])
        }

        Task {
            do {
                try await RulesService.shared.updateRule(rules[index])
            } catch {
                // Rollback on failure
                let toggledBack = rules[index]
                if toggledBack.isEnabled {
                    screenTime.unapplyRule(toggledBack)
                } else {
                    screenTime.applyRule(toggledBack)
                }
                withAnimation {
                    rules[index].isEnabled.toggle()
                }
            }
        }
    }

    func deleteRule(_ rule: Rule) {
        HapticService.impact(.heavy)
        let backup = rules
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            rules.removeAll { $0.id == rule.id }
        }

        ScreenTimeService.shared.deleteRuleData(for: rule.id)

        Task {
            do {
                try await RulesService.shared.deleteRule(rule)
            } catch {
                // Rollback on failure — re-apply shield if it was enabled
                if rule.isEnabled {
                    ScreenTimeService.shared.applyRule(rule)
                }
                withAnimation {
                    rules = backup
                }
            }
        }
    }

    // MARK: - Focus Flow

    func startFocusFlow() {
        dailyGoal = ""
        focusFlowPhase = .goalEntry
        showFocusFlow = true
    }

    func submitGoal() {
        HapticService.impact(.medium)
        focusStartDate = Date()
        withAnimation(.easeInOut(duration: 0.35)) {
            focusFlowPhase = .lockScreen
        }

        // Block distracting apps during focus
        ScreenTimeService.shared.applyFocusShield()

        // Start a focus session in Supabase
        Task {
            do {
                currentSessionId = try await SessionService.shared.startSession(goal: dailyGoal)
            } catch {
                // Session tracking failed — continue anyway
            }
        }
    }

    func requestUnlock() {
        // TODO: Re-enable tier gate when ready to enforce subscriptions
        // if userTier == "free" && verificationsRemaining <= 0 {
        //     showPaywall = true
        //     return
        // }

        HapticService.impact(.medium)
        blockState = .unlocking
        withAnimation(.easeInOut(duration: 0.35)) {
            focusFlowPhase = .camera
        }
    }

    func photoCaptured(image: UIImage?) async {
        guard let image else {
            // No image — fall back to camera
            blockState = .blocked
            withAnimation(.easeInOut(duration: 0.35)) {
                focusFlowPhase = .camera
            }
            return
        }

        // Show verifying state
        isVerifying = true
        verificationError = nil

        do {
            let approved = try await AnthropicService.shared.verifyPhoto(image: image, goal: dailyGoal)

            if approved {
                isVerifying = false
                await handleVerificationSuccess()
            } else {
                isVerifying = false
                handleVerificationDenied()
            }
        } catch let error as AnthropicService.VerificationError where error == .sensitiveContent {
            isVerifying = false
            verificationError = error.localizedDescription
            handleVerificationDenied()
        } catch {
            isVerifying = false
            verificationError = error.localizedDescription
            HapticService.notification(.warning)
            // Return to camera on error
            blockState = .unlocking
            withAnimation(.easeInOut(duration: 0.35)) {
                focusFlowPhase = .camera
            }
        }
    }

    private func handleVerificationSuccess() async {
        HapticService.notification(.success)

        // Remove focus shield — user earned their unlock
        ScreenTimeService.shared.removeFocusShield()

        // End session as verified
        if let sessionId = currentSessionId {
            try? await SessionService.shared.endSession(id: sessionId, verified: true)
        }

        // Update streak
        previousStreak = displayedStreak
        do {
            let updatedStreak = try await SessionService.shared.updateStreak()
            newStreak = updatedStreak
        } catch {
            newStreak = previousStreak + 1
        }

        if userTier == "free" {
            verificationsRemaining = max(0, verificationsRemaining - 1)
        }

        // Refresh session data so cards update immediately
        await loadSessionData()

        // Transition to success
        blockState = .unlockSuccess
        displayedStreak = previousStreak
        flameAppeared = false
        streakLabelVisible = false
        streakSubtitleVisible = false

        withAnimation(.easeInOut(duration: 0.35)) {
            focusFlowPhase = .unlockSuccess
        }

        // Choreographed reveal sequence
        try? await Task.sleep(for: .milliseconds(300))
        withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
            flameAppeared = true
        }
        try? await Task.sleep(for: .milliseconds(300))
        withAnimation(.spring(response: 0.6, dampingFraction: 0.72)) {
            displayedStreak = newStreak
        }
        HapticService.impact(.light)
        try? await Task.sleep(for: .milliseconds(300))
        withAnimation(.easeOut(duration: 0.35)) {
            streakLabelVisible = true
        }
        try? await Task.sleep(for: .milliseconds(300))
        withAnimation(.easeOut(duration: 0.4)) {
            streakSubtitleVisible = true
        }
    }

    private func handleVerificationDenied() {
        HapticService.notification(.error)
        blockState = .unlockDenied

        // End session as not verified
        if let sessionId = currentSessionId {
            Task {
                try? await SessionService.shared.endSession(id: sessionId, verified: false)
            }
        }

        // After a short delay, return to camera for retry
        Task {
            try? await Task.sleep(for: .seconds(2))
            blockState = .unlocking
            withAnimation(.easeInOut(duration: 0.35)) {
                focusFlowPhase = .camera
            }
            verificationError = nil
        }
    }

    func cancelCamera() {
        blockState = .blocked
        withAnimation(.easeInOut(duration: 0.35)) {
            focusFlowPhase = .lockScreen
        }
    }

    func finishFocusFlow() {
        ScreenTimeService.shared.removeFocusShield()
        showFocusFlow = false
        focusStartDate = nil
        blockState = .unblocked
        currentSessionId = nil
    }

    func cancelFocusFlow() {
        ScreenTimeService.shared.removeFocusShield()
        showFocusFlow = false
        focusStartDate = nil
        currentSessionId = nil
    }
}

// MARK: - AnthropicService.VerificationError Equatable

extension AnthropicService.VerificationError: Equatable {
    static func == (lhs: AnthropicService.VerificationError, rhs: AnthropicService.VerificationError) -> Bool {
        switch (lhs, rhs) {
        case (.sensitiveContent, .sensitiveContent): return true
        case (.imageCompressionFailed, .imageCompressionFailed): return true
        case (.invalidResponse, .invalidResponse): return true
        case (.networkError, .networkError): return true
        default: return false
        }
    }
}
