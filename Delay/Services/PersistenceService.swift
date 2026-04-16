import Foundation

/// Persists settings and shared widget data via UserDefaults + App Group.
final class PersistenceService: @unchecked Sendable {
    static let shared = PersistenceService()

    /// App Group suite for sharing data with the widget extension.
    /// Update this to match your actual App Group identifier.
    static let appGroupId = "group.com.delay.app"

    private let defaults = UserDefaults.standard
    private let sharedDefaults: UserDefaults?

    private init() {
        sharedDefaults = UserDefaults(suiteName: Self.appGroupId)
    }

    // MARK: - Keys

    private enum Key {
        static let notificationsEnabled = "settings.notificationsEnabled"
        static let blockIntensity = "settings.blockIntensity"
        static let photoVerification = "settings.photoVerification"
        static let hapticFeedback = "settings.hapticFeedback"
        static let cachedTier = "user.cachedTier"
        static let onboardingComplete = "user.onboardingComplete"
        static let screenTimeAuthorized = "user.screenTimeAuthorized"

        // Shared (App Group) keys for widgets
        static let currentStreak = "shared.currentStreak"
        static let longestStreak = "shared.longestStreak"
        static let minutesSavedToday = "shared.minutesSavedToday"
        static let focusesToday = "shared.focusesToday"
    }

    // MARK: - Settings

    var notificationsEnabled: Bool {
        get { defaults.bool(forKey: Key.notificationsEnabled) }
        set { defaults.set(newValue, forKey: Key.notificationsEnabled) }
    }

    var blockIntensity: String {
        get { defaults.string(forKey: Key.blockIntensity) ?? "Full" }
        set { defaults.set(newValue, forKey: Key.blockIntensity) }
    }

    var photoVerification: Bool {
        get {
            if defaults.object(forKey: Key.photoVerification) == nil { return true }
            return defaults.bool(forKey: Key.photoVerification)
        }
        set { defaults.set(newValue, forKey: Key.photoVerification) }
    }

    var hapticFeedback: Bool {
        get {
            if defaults.object(forKey: Key.hapticFeedback) == nil { return true }
            return defaults.bool(forKey: Key.hapticFeedback)
        }
        set { defaults.set(newValue, forKey: Key.hapticFeedback) }
    }

    // MARK: - User State

    var cachedTier: String {
        get { defaults.string(forKey: Key.cachedTier) ?? "free" }
        set { defaults.set(newValue, forKey: Key.cachedTier) }
    }

    var onboardingComplete: Bool {
        get { defaults.bool(forKey: Key.onboardingComplete) }
        set { defaults.set(newValue, forKey: Key.onboardingComplete) }
    }

    var screenTimeAuthorized: Bool {
        get { sharedDefaults?.bool(forKey: Key.screenTimeAuthorized) ?? false }
        set { sharedDefaults?.set(newValue, forKey: Key.screenTimeAuthorized) }
    }

    // MARK: - Shared Data (App Group — read by widgets)

    var currentStreak: Int {
        get { sharedDefaults?.integer(forKey: Key.currentStreak) ?? 0 }
        set { sharedDefaults?.set(newValue, forKey: Key.currentStreak) }
    }

    var longestStreak: Int {
        get { sharedDefaults?.integer(forKey: Key.longestStreak) ?? 0 }
        set { sharedDefaults?.set(newValue, forKey: Key.longestStreak) }
    }

    var minutesSavedToday: Int {
        get { sharedDefaults?.integer(forKey: Key.minutesSavedToday) ?? 0 }
        set { sharedDefaults?.set(newValue, forKey: Key.minutesSavedToday) }
    }

    var focusesToday: Int {
        get { sharedDefaults?.integer(forKey: Key.focusesToday) ?? 0 }
        set { sharedDefaults?.set(newValue, forKey: Key.focusesToday) }
    }
}
