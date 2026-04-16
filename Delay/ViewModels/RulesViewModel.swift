import SwiftUI
import FamilyControls

@Observable
final class RulesViewModel {
    var rules: [Rule] = []

    @MainActor
    func loadRules() async {
        guard SupabaseService.shared.isAuthenticated else { return }
        do {
            rules = try await RulesService.shared.fetchRules()
        } catch {
            // Keep current rules on error
        }
    }

    @MainActor
    func addRule(_ rule: Rule, selection: FamilyActivitySelection) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            rules.append(rule)
        }

        let screenTime = ScreenTimeService.shared
        screenTime.saveSelection(selection, for: rule.id)
        if rule.isEnabled {
            screenTime.applyRule(rule)
        }

        Task {
            do {
                try await RulesService.shared.createRule(rule)
            } catch {
                screenTime.deleteRuleData(for: rule.id)
                await MainActor.run {
                    withAnimation {
                        rules.removeAll { $0.id == rule.id }
                    }
                }
            }
        }
    }

    @MainActor
    func deleteRule(_ rule: Rule) {
        let backup = rules
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            rules.removeAll { $0.id == rule.id }
        }

        ScreenTimeService.shared.deleteRuleData(for: rule.id)

        Task {
            do {
                try await RulesService.shared.deleteRule(rule)
            } catch {
                if rule.isEnabled {
                    ScreenTimeService.shared.applyRule(rule)
                }
                await MainActor.run {
                    withAnimation {
                        rules = backup
                    }
                }
            }
        }
    }

    @MainActor
    func toggleRule(_ rule: Rule) {
        guard let index = rules.firstIndex(where: { $0.id == rule.id }) else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            rules[index].isEnabled.toggle()
        }

        let screenTime = ScreenTimeService.shared
        let updatedRule = rules[index]
        if updatedRule.isEnabled {
            screenTime.applyRule(updatedRule)
        } else {
            screenTime.unapplyRule(updatedRule)
        }

        Task {
            do {
                try await RulesService.shared.updateRule(updatedRule)
            } catch {
                if updatedRule.isEnabled {
                    screenTime.unapplyRule(updatedRule)
                } else {
                    screenTime.applyRule(updatedRule)
                }
                await MainActor.run {
                    withAnimation {
                        guard let idx = rules.firstIndex(where: { $0.id == rule.id }) else { return }
                        rules[idx].isEnabled.toggle()
                    }
                }
            }
        }
    }
}
