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
                    // Goal section
                    goalSection

                    // Goal input
                    goalInput

                    // Goals list
                    if viewModel.goals.isEmpty {
                        emptyState
                    } else {
                        goalsList
                    }

                    // Bedtime rules placeholder
                    bedtimePlaceholder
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
    }

    // MARK: - Goal Section Header

    private var goalSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Set your goal")
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)

            Text("What will you do while your apps are blocked?")
                .font(.delayBody)
                .foregroundStyle(DelayTheme.Colors.textSecondary)
        }
    }

    // MARK: - Goal Input

    private var goalInput: some View {
        HStack(spacing: 12) {
            TextField("Enter a goal...", text: $viewModel.newGoalText)
                .font(.delayBody)
                .padding(14)
                .background(DelayTheme.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))
                .overlay(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.small)
                        .stroke(DelayTheme.Colors.input, lineWidth: 1)
                )
                .onSubmit {
                    viewModel.addGoal()
                }

            Button(action: { viewModel.addGoal() }) {
                Text("Add")
                    .font(.delayHeadline)
                    .foregroundStyle(DelayTheme.Colors.primaryInverse)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .background(viewModel.canAddGoal
                        ? DelayTheme.Colors.primary
                        : DelayTheme.Colors.textTertiary)
                    .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))
            }
            .disabled(!viewModel.canAddGoal)
        }
    }

    // MARK: - Goals List

    private var goalsList: some View {
        VStack(spacing: 0) {
            ForEach(viewModel.goals) { goal in
                GoalRow(
                    goal: goal,
                    onToggle: { viewModel.toggleGoalCompletion(goal) },
                    onDelete: { viewModel.deleteGoal(goal) }
                )

                if goal.id != viewModel.goals.last?.id {
                    Divider()
                        .foregroundStyle(DelayTheme.Colors.border)
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "target")
                .font(.delayDisplay)
                .foregroundStyle(DelayTheme.Colors.textTertiary)

            Text("No goals yet")
                .font(.delayHeadline)
                .foregroundStyle(DelayTheme.Colors.textSecondary)

            Text("Add a goal above to get started")
                .font(.delayBody)
                .foregroundStyle(DelayTheme.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DelayTheme.Spacing.xxl)
    }

    // MARK: - Bedtime Placeholder

    private var bedtimePlaceholder: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Bedtime rules")
                    .font(.delayTitle)
                    .foregroundStyle(DelayTheme.Colors.textTertiary)

                Spacer()

                Text("Coming soon")
                    .font(.delayCaptionSmall)
                    .foregroundStyle(DelayTheme.Colors.textTertiary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(DelayTheme.Colors.muted)
                    .clipShape(Capsule())
            }

            HStack(spacing: 12) {
                Image(systemName: "moon.fill")
                    .font(.delayHeadline)
                    .foregroundStyle(DelayTheme.Colors.textTertiary)

                Text("Set a bedtime to automatically block apps")
                    .font(.delayBody)
                    .foregroundStyle(DelayTheme.Colors.textTertiary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DelayTheme.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))
            .overlay(
                RoundedRectangle(cornerRadius: DelayTheme.Radius.small)
                    .stroke(DelayTheme.Colors.border, lineWidth: 1)
            )
        }
        .padding(.top, DelayTheme.Spacing.md)
    }
}

#Preview {
    RulesView()
}
