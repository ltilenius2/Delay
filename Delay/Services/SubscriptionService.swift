import Foundation
import RevenueCat

/// Manages subscriptions via RevenueCat.
/// Single source of truth for entitlement status, replacing Supabase-only tier checks.
@Observable
@MainActor
final class SubscriptionService {
    static let shared = SubscriptionService()

    // MARK: - Constants

    /// The entitlement identifier configured in RevenueCat dashboard.
    static let proEntitlementID = "Delay Pro"

    /// The offering identifier configured in RevenueCat dashboard.
    static let offeringID = "Delay pro"

    /// Product identifiers for offerings.
    enum ProductID {
        static let monthly = "monthly"
        static let yearly = "yearly"
    }

    // MARK: - Published State

    /// Whether the user has an active "Delay Pro" entitlement.
    var isProUser: Bool = false

    /// Current customer info from RevenueCat.
    var customerInfo: CustomerInfo?

    /// The "Delay pro" offering for the paywall.
    var proOffering: Offering?

    /// Loading state.
    var isLoading: Bool = false

    /// Last error message.
    var errorMessage: String?

    private let persistence = PersistenceService.shared

    private init() {}

    // MARK: - Configuration

    /// Call once at app launch to configure the RevenueCat SDK.
    func configure() {
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: Config.revenueCatAPIKey)
    }

    /// Set the RevenueCat app user ID after authentication.
    /// Call this after Supabase sign-in so purchases are tied to the user.
    func setUserID(_ userID: String) async {
        do {
            let (customerInfo, _) = try await Purchases.shared.logIn(userID)
            updateState(from: customerInfo)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Clear the user on sign-out.
    func resetUser() async {
        do {
            let customerInfo = try await Purchases.shared.logOut()
            updateState(from: customerInfo)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Customer Info

    /// Refresh customer info and entitlement status.
    func refreshCustomerInfo() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            updateState(from: info)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Check if a specific entitlement is active.
    func isEntitlementActive(_ entitlementID: String) -> Bool {
        customerInfo?.entitlements.all[entitlementID]?.isActive == true
    }

    // MARK: - Offerings

    /// Fetch the "Delay pro" offering from RevenueCat.
    func fetchOfferings() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let offerings = try await Purchases.shared.offerings()
            proOffering = offerings.offering(identifier: Self.offeringID) ?? offerings.current
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Purchases

    /// Purchase a specific package.
    @discardableResult
    func purchase(package: Package) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil

        do {
            let result = try await Purchases.shared.purchase(package: package)

            if !result.userCancelled {
                updateState(from: result.customerInfo)
                return true
            }
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Restore previous purchases.
    @discardableResult
    func restorePurchases() async -> Bool {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil

        do {
            let info = try await Purchases.shared.restorePurchases()
            updateState(from: info)
            return isProUser
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Private

    private func updateState(from info: CustomerInfo) {
        customerInfo = info
        isProUser = info.entitlements.all[Self.proEntitlementID]?.isActive == true

        // Sync tier to persistence and Supabase
        let tier = isProUser ? "pro" : "free"
        persistence.cachedTier = tier

        // Sync to Supabase in background
        Task {
            try? await SupabaseService.shared.updateProfile(ProfileUpdate(tier: tier))
        }
    }
}
