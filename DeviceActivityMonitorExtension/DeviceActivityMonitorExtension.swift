import DeviceActivity
import ManagedSettings
import Foundation

class DeviceActivityMonitorExtension: DeviceActivityMonitor {

    private let sharedDefaults = UserDefaults(suiteName: "group.com.delay.app")

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)

        // Clear shields at the start of each new monitoring interval (daily reset)
        let ruleId = ruleId(from: activity)
        let store = ManagedSettingsStore(named: storeName(for: ruleId))
        store.clearAllSettings()
    }

    override func eventDidReachThreshold(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventDidReachThreshold(event, activity: activity)

        // Time limit reached — apply shield to block the apps
        let ruleId = ruleId(from: activity)
        guard let selection = loadSelection(for: ruleId) else { return }

        let store = ManagedSettingsStore(named: storeName(for: ruleId))

        if !selection.applicationTokens.isEmpty {
            store.shield.applications = selection.applicationTokens
        }
        if !selection.categoryTokens.isEmpty {
            store.shield.applicationCategories = .specific(selection.categoryTokens)
        }
        if !selection.webDomainTokens.isEmpty {
            store.shield.webDomains = selection.webDomainTokens
        }
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)

        let ruleId = ruleId(from: activity)
        let store = ManagedSettingsStore(named: storeName(for: ruleId))
        store.clearAllSettings()
    }

    // MARK: - Helpers

    private func ruleId(from activity: DeviceActivityName) -> String {
        // Activity names are formatted as "rule.<UUID>"
        let raw = activity.rawValue
        if raw.hasPrefix("rule.") {
            return String(raw.dropFirst(5))
        }
        return raw
    }

    private func storeName(for ruleId: String) -> ManagedSettingsStore.Name {
        ManagedSettingsStore.Name(rawValue: "rule.\(ruleId)")
    }

    private func loadSelection(for ruleId: String) -> SelectionData? {
        guard let data = sharedDefaults?.data(forKey: "rule.selection.\(ruleId)") else { return nil }
        return try? JSONDecoder().decode(SelectionData.self, from: data)
    }
}

// Minimal decodable type matching FamilyActivitySelection's encoded format
// The extension uses FamilyControls types indirectly via ManagedSettings
import FamilyControls

private typealias SelectionData = FamilyActivitySelection
