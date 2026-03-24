import SwiftUI

@Observable
final class RulesViewModel {
    var goals: [Goal] = [
        Goal(title: "Go on a walk"),
        Goal(title: "Go to the gym"),
        Goal(title: "Finish my to-do list"),
    ]

    var newGoalText: String = ""
    var isAddingGoal: Bool = false

    var canAddGoal: Bool {
        !newGoalText.trimmingCharacters(in: .whitespaces).isEmpty
    }

    func addGoal() {
        guard canAddGoal else { return }
        let goal = Goal(title: newGoalText.trimmingCharacters(in: .whitespaces))
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            goals.append(goal)
        }
        newGoalText = ""
        isAddingGoal = false
    }

    func deleteGoal(_ goal: Goal) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            goals.removeAll { $0.id == goal.id }
        }
    }

    func toggleGoalCompletion(_ goal: Goal) {
        guard let index = goals.firstIndex(where: { $0.id == goal.id }) else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            goals[index].isCompleted.toggle()
        }
    }
}
