import SwiftUI
import UserNotifications

@main
struct DelayApp: App {
    @State private var notificationDelegate = NotificationDelegate()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)
                .task {
                    UNUserNotificationCenter.current().delegate = notificationDelegate
                    await NotificationService.shared.checkAuthorizationStatus()
                }
        }
    }
}

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
