import UserNotifications

@Observable @MainActor
final class NotificationService {
    static let shared = NotificationService()

    var isAuthorized: Bool = false

    private init() {}

    func requestPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            isAuthorized = granted
        } catch {
            isAuthorized = false
        }
    }

    func checkAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    nonisolated func sendTestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Delay"
        content.body = "Notifications are working! Stay focused."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
        let request = UNNotificationRequest(identifier: "test", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }
}
