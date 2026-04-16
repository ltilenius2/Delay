import SwiftUI

struct RulesView: View {
    @State private var viewModel = RulesViewModel()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            Text("Rules")
                .font(.delayDisplay)
                .foregroundStyle(.white)
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.top, DelayTheme.Spacing.md)

            ScrollView {
                VStack(alignment: .leading, spacing: DelayTheme.Spacing.xl) {
                    // Section header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your rules")
                            .font(.delayTitle)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)

                        Text("Manage your screen time limits and blocking schedules")
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textSecondary)
                    }

                    // Rules list
                    if viewModel.rules.isEmpty {
                        emptyState
                    } else {
                        rulesList
                    }
                }
                .padding(DelayTheme.Spacing.lg)
                .background(DelayTheme.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.large))
                .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.top, DelayTheme.Spacing.lg)
            }
        }
        .delayGridBackground()
        .task {
            await viewModel.loadRules()
        }
    }

    // MARK: - Rules List

    private var rulesList: some View {
        VStack(spacing: 0) {
            ForEach(viewModel.rules) { rule in
                RuleRow(
                    rule: rule,
                    onToggle: { viewModel.toggleRule(rule) },
                    onDelete: { viewModel.deleteRule(rule) }
                )

                if rule.id != viewModel.rules.last?.id {
                    Divider()
                        .foregroundStyle(DelayTheme.Colors.border)
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "shield")
                .font(.delayDisplay)
                .foregroundStyle(DelayTheme.Colors.textTertiary)

            Text("No rules yet")
                .font(.delayHeadline)
                .foregroundStyle(DelayTheme.Colors.textSecondary)

            Text("Add a rule to start managing your screen time")
                .font(.delayBody)
                .foregroundStyle(DelayTheme.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DelayTheme.Spacing.xxl)
    }
}

#Preview {
    RulesView()
}
