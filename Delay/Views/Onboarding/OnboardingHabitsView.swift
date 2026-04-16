import SwiftUI

struct OnboardingHabitsView: View {
    @Bindable var viewModel: OnboardingViewModel
    @State private var titleVisible = false
    @State private var visibleRows: Set<Int> = []
    @State private var buttonVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader()

            Text("What habits would\nyou like to change?")
                .font(.delayDisplay)
                .foregroundStyle(DelayTheme.Colors.textPrimary)
                .multilineTextAlignment(.center)
                .opacity(titleVisible ? 1 : 0)
                .offset(y: titleVisible ? 0 : 20)
                .padding(.top, DelayTheme.Spacing.lg)
                .padding(.bottom, DelayTheme.Spacing.lg)

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(
                        Array(OnboardingViewModel.availableHabits.enumerated()),
                        id: \.offset
                    ) { index, habit in
                        HabitRow(
                            name: habit.name,
                            icon: habit.icon,
                            isSelected: viewModel.selectedHabits.contains(habit.name),
                            isVisible: visibleRows.contains(index),
                            reduceMotion: reduceMotion
                        ) {
                            if reduceMotion {
                                viewModel.toggleHabit(habit.name)
                            } else {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                    viewModel.toggleHabit(habit.name)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, DelayTheme.Spacing.lg)
            }

            Button(action: { viewModel.advance() }) {
                Text("Continue")
                    .delayPrimaryButton()
            }
            .padding(.horizontal, DelayTheme.Spacing.lg)
            .padding(.top, DelayTheme.Spacing.md)
            .padding(.bottom, DelayTheme.Spacing.xl)
            .opacity(buttonVisible ? 1 : 0)
            .offset(y: buttonVisible ? 0 : 10)
        }
        .onAppear {
            if reduceMotion {
                titleVisible = true
                visibleRows = Set(0..<OnboardingViewModel.availableHabits.count)
                buttonVisible = true
                return
            }
            withAnimation(.easeOut(duration: 0.6)) { titleVisible = true }
            for i in 0..<OnboardingViewModel.availableHabits.count {
                let _ = withAnimation(.easeOut(duration: 0.4).delay(0.25 + Double(i) * 0.06)) {
                    visibleRows.insert(i)
                }
            }
            withAnimation(.easeOut(duration: 0.4).delay(0.95)) { buttonVisible = true }
        }
    }
}

// MARK: - Habit Row

private struct HabitRow: View {
    let name: String
    let icon: String
    let isSelected: Bool
    let isVisible: Bool
    let reduceMotion: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(
                        isSelected ? DelayTheme.Colors.primary : DelayTheme.Colors.textSecondary
                    )
                    .frame(width: 24)

                Text(name)
                    .font(.delayBody)
                    .foregroundStyle(DelayTheme.Colors.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer()

                // Checkbox
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isSelected ? DelayTheme.Colors.primary : Color.clear)
                        .frame(width: 24, height: 24)

                    RoundedRectangle(cornerRadius: 6)
                        .stroke(
                            isSelected ? DelayTheme.Colors.primary : DelayTheme.Colors.border,
                            lineWidth: isSelected ? 2 : 1.5
                        )
                        .frame(width: 24, height: 24)

                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .scaleEffect(isSelected ? 1 : 0.01)
                        .opacity(isSelected ? 1 : 0)
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(
                isSelected
                    ? DelayTheme.Colors.primary.opacity(0.05)
                    : DelayTheme.Colors.card
            )
            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: DelayTheme.Radius.medium)
                    .stroke(
                        isSelected ? DelayTheme.Colors.primary.opacity(0.4) : DelayTheme.Colors.border,
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
        }
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 14)
    }
}
