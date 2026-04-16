import UIKit

enum HapticService {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        guard PersistenceService.shared.hapticFeedback else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        guard PersistenceService.shared.hapticFeedback else { return }
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }

    static func selection() {
        guard PersistenceService.shared.hapticFeedback else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
