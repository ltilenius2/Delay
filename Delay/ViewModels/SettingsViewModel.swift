import SwiftUI

@Observable @MainActor
final class SettingsViewModel {
    var notificationsEnabled: Bool {
        didSet { persistence.notificationsEnabled = notificationsEnabled }
    }
    var blockIntensity: String {
        didSet { persistence.blockIntensity = blockIntensity }
    }
    var photoVerification: Bool {
        didSet { persistence.photoVerification = photoVerification }
    }
    var hapticFeedback: Bool {
        didSet { persistence.hapticFeedback = hapticFeedback }
    }
    var testNotificationSent: Bool = false

    private let persistence = PersistenceService.shared

    static let blockIntensityOptions = ["Full", "Partial"]

    init() {
        notificationsEnabled = persistence.notificationsEnabled
        blockIntensity = persistence.blockIntensity
        photoVerification = persistence.photoVerification
        hapticFeedback = persistence.hapticFeedback
    }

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
