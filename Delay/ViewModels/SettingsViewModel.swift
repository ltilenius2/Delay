import SwiftUI

@Observable @MainActor
final class SettingsViewModel {
    var notificationsEnabled: Bool = false
    var blockIntensity: String = "Full"
    var photoVerification: Bool = true
    var hapticFeedback: Bool = true
    var testNotificationSent: Bool = false

    static let blockIntensityOptions = ["Full", "Partial"]

    func onAppear() {
        Task {
            await NotificationService.shared.checkAuthorizationStatus()
            notificationsEnabled = NotificationService.shared.isAuthorized
        }
    }

    func toggleNotifications(_ enabled: Bool) {
        if enabled {
            Task {
                await NotificationService.shared.requestPermission()
                notificationsEnabled = NotificationService.shared.isAuthorized
            }
        }
    }

    func sendTestNotification() {
        Task {
            // Ensure we have permission first
            if !NotificationService.shared.isAuthorized {
                await NotificationService.shared.requestPermission()
            }
            if NotificationService.shared.isAuthorized {
                NotificationService.shared.sendTestNotification()
                testNotificationSent = true
                try? await Task.sleep(for: .seconds(2))
                testNotificationSent = false
            }
        }
    }
}
