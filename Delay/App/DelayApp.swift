import SwiftUI
import UserNotifications
import RevenueCat
import FamilyControls

@main
struct DelayApp: App {
    @State private var notificationDelegate = NotificationDelegate()

    init() {
        // Configure RevenueCat as early as possible
        SubscriptionService.shared.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)
                .task {
                    // Restore Supabase session
                    await SupabaseService.shared.restoreSession()
                    SupabaseService.shared.listenToAuthChanges()

                    // Link RevenueCat to authenticated user
                    if let userId = SupabaseService.shared.currentUserId {
                        await SubscriptionService.shared.setUserID(userId.uuidString)
                    }

                    // Refresh entitlements and fetch offerings
                    await SubscriptionService.shared.refreshCustomerInfo()
                    await SubscriptionService.shared.fetchOfferings()

                    // Screen Time: refresh authorization and re-apply shields
                    ScreenTimeService.shared.refreshAuthorizationStatus()
                    if SupabaseService.shared.isAuthenticated {
                        let rules = (try? await RulesService.shared.fetchRules()) ?? []
                        ScreenTimeService.shared.reapplyAllShields(rules: rules)
                    }

                    // Notification setup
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
