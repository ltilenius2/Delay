import Foundation
@preconcurrency import FamilyControls
import ManagedSettings
import DeviceActivity

@Observable
@MainActor
final class ScreenTimeService {
    static let shared = ScreenTimeService()

    var authorizationStatus: AuthorizationStatus = .notDetermined

    nonisolated(unsafe) private let center = AuthorizationCenter.shared
    private let activityCenter = DeviceActivityCenter()
    private let sharedDefaults = UserDefaults(suiteName: PersistenceService.appGroupId)

    private init() {
        authorizationStatus = center.authorizationStatus
    }

    // MARK: - Authorization

    func requestAuthorization() async {
        do {
            try await center.requestAuthorization(for: .individual)
            authorizationStatus = center.authorizationStatus
            PersistenceService.shared.screenTimeAuthorized = (authorizationStatus == .approved)
        } catch {
            authorizationStatus = center.authorizationStatus
            PersistenceService.shared.screenTimeAuthorized = false
        }
    }

    func refreshAuthorizationStatus() {
        authorizationStatus = center.authorizationStatus
        PersistenceService.shared.screenTimeAuthorized = (authorizationStatus == .approved)
    }

    // MARK: - Focus Selection (main distracting apps)

    private let focusSelectionKey = "focus.selection"
    private let focusStoreId = "focus.shield"

    func saveFocusSelection(_ selection: FamilyActivitySelection) {
        guard let data = try? JSONEncoder().encode(selection) else { return }
        sharedDefaults?.set(data, forKey: focusSelectionKey)
    }

    func loadFocusSelection() -> FamilyActivitySelection? {
        guard let data = sharedDefaults?.data(forKey: focusSelectionKey) else { return nil }
        return try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    }

    var hasFocusAppsSelected: Bool {
        guard let selection = loadFocusSelection() else { return false }
        return !selection.applicationTokens.isEmpty ||
               !selection.categoryTokens.isEmpty ||
               !selection.webDomainTokens.isEmpty
    }

    func applyFocusShield() {
        guard authorizationStatus == .approved,
              let selection = loadFocusSelection() else { return }

        let store = ManagedSettingsStore(named: .init(rawValue: focusStoreId))
        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : .specific(selection.categoryTokens)
        store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
    }

    func removeFocusShield() {
        let store = ManagedSettingsStore(named: .init(rawValue: focusStoreId))
        store.clearAllSettings()
    }

    // MARK: - Activity Selection Storage (per-rule)

    func saveSelection(_ selection: FamilyActivitySelection, for ruleId: UUID) {
        guard let data = try? JSONEncoder().encode(selection) else { return }
        sharedDefaults?.set(data, forKey: selectionKey(for: ruleId))
    }

    func loadSelection(for ruleId: UUID) -> FamilyActivitySelection? {
        guard let data = sharedDefaults?.data(forKey: selectionKey(for: ruleId)) else { return nil }
        return try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    }

    func removeSelection(for ruleId: UUID) {
        sharedDefaults?.removeObject(forKey: selectionKey(for: ruleId))
    }

    private func selectionKey(for ruleId: UUID) -> String {
        "rule.selection.\(ruleId.uuidString)"
    }

    // MARK: - Shield Management

    func applyShield(for rule: Rule) {
        guard let selection = loadSelection(for: rule.id) else { return }
        let store = ManagedSettingsStore(named: storeName(for: rule.id))

        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : .specific(selection.categoryTokens)
        store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
    }

    func removeShield(for ruleId: UUID) {
        let store = ManagedSettingsStore(named: storeName(for: ruleId))
        store.clearAllSettings()
    }

    private func storeName(for ruleId: UUID) -> ManagedSettingsStore.Name {
        ManagedSettingsStore.Name(rawValue: "rule.\(ruleId.uuidString)")
    }

    // MARK: - Device Activity Monitoring (time-based rules)

    func startMonitoring(for rule: Rule) {
        guard loadSelection(for: rule.id) != nil else { return }

        let activityName = DeviceActivityName(rawValue: "rule.\(rule.id.uuidString)")

        // Monitor from now until end of day, resetting daily
        let now = Calendar.current.dateComponents([.hour, .minute, .second], from: Date())
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0, second: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59, second: 59),
            repeats: true
        )

        let threshold = DateComponents(minute: rule.minuteLimit)
        let eventName = DeviceActivityEvent.Name(rawValue: "rule.\(rule.id.uuidString).threshold")
        let selection = loadSelection(for: rule.id)!
        let event = DeviceActivityEvent(
            applications: selection.applicationTokens,
            categories: selection.categoryTokens,
            webDomains: selection.webDomainTokens,
            threshold: threshold
        )

        do {
            try activityCenter.startMonitoring(
                activityName,
                during: schedule,
                events: [eventName: event]
            )
        } catch {
            // Monitoring failed — log but don't crash
        }
    }

    func stopMonitoring(for ruleId: UUID) {
        let activityName = DeviceActivityName(rawValue: "rule.\(ruleId.uuidString)")
        activityCenter.stopMonitoring([activityName])
    }

    // MARK: - Rule Lifecycle

    func applyRule(_ rule: Rule) {
        guard authorizationStatus == .approved else { return }

        // All intensities use time-based monitoring so the minuteLimit is respected.
        // The DeviceActivityMonitorExtension applies the shield when the threshold is reached.
        startMonitoring(for: rule)
    }

    func unapplyRule(_ rule: Rule) {
        removeShield(for: rule.id)
        stopMonitoring(for: rule.id)
    }

    func deleteRuleData(for ruleId: UUID) {
        removeShield(for: ruleId)
        stopMonitoring(for: ruleId)
        removeSelection(for: ruleId)
    }

    // MARK: - Re-apply on Launch

    func reapplyAllShields(rules: [Rule]) {
        guard authorizationStatus == .approved else { return }

        for rule in rules where rule.isEnabled {
            applyRule(rule)
        }
    }
}
