import SwiftUI

struct GoalRow: View {
    let goal: Goal
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            // Checkbox
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .stroke(
                            goal.isCompleted ? DelayTheme.Colors.success : DelayTheme.Colors.textTertiary,
                            lineWidth: 2
                        )
                        .frame(width: 24, height: 24)

                    if goal.isCompleted {
                        Circle()
                            .fill(DelayTheme.Colors.success)
                            .frame(width: 24, height: 24)

                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .buttonStyle(.plain)

            // Title
            Text(goal.title)
                .font(.delayBody)
                .foregroundStyle(goal.isCompleted
                    ? DelayTheme.Colors.textTertiary
                    : DelayTheme.Colors.textPrimary)
                .strikethrough(goal.isCompleted)

            Spacer()
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .swipeActions(edge: .trailing) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

#Preview {
    List {
        GoalRow(
            goal: Goal(title: "Go on a walk"),
            onToggle: {},
            onDelete: {}
        )
        GoalRow(
            goal: Goal(title: "Go to the gym", isCompleted: true),
            onToggle: {},
            onDelete: {}
        )
    }
    .listStyle(.plain)
}
