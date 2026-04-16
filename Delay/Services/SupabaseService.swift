import Foundation
import Supabase
import Auth

@Observable
@MainActor
final class SupabaseService {
    static let shared = SupabaseService()

    let client: SupabaseClient

    // MARK: - Auth State

    var isAuthenticated: Bool = false
    var currentUserId: UUID?

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: Config.supabaseURL)!,
            supabaseKey: Config.supabaseAnonKey
        )
    }

    // MARK: - Session

    func restoreSession() async {
        do {
            let session = try await client.auth.session
            isAuthenticated = true
            currentUserId = session.user.id
        } catch {
            isAuthenticated = false
            currentUserId = nil
        }
    }

    func listenToAuthChanges() {
        Task {
            for await (event, session) in client.auth.authStateChanges {
                switch event {
                case .signedIn, .tokenRefreshed:
                    isAuthenticated = true
                    currentUserId = session?.user.id
                    // Sync RevenueCat user ID on sign-in
                    if let userId = session?.user.id {
                        await SubscriptionService.shared.setUserID(userId.uuidString)
                    }
                case .signedOut:
                    isAuthenticated = false
                    currentUserId = nil
                    await SubscriptionService.shared.resetUser()
                default:
                    break
                }
            }
        }
    }

    // MARK: - Apple Sign-In

    func signInWithApple(idToken: String, nonce: String) async throws {
        try await client.auth.signInWithIdToken(
            credentials: .init(provider: .apple, idToken: idToken, nonce: nonce)
        )
    }

    // MARK: - Email Auth

    func signInWithEmail(email: String, password: String) async throws {
        try await client.auth.signIn(email: email, password: password)
    }

    func signUp(email: String, password: String) async throws {
        try await client.auth.signUp(email: email, password: password)
    }

    // MARK: - Sign Out

    func signOut() async throws {
        try await client.auth.signOut()
    }

    // MARK: - Profile

    func fetchProfile() async throws -> Profile {
        guard let userId = currentUserId else { throw AuthError.notAuthenticated }
        return try await client.from("profiles")
            .select()
            .eq("id", value: userId.uuidString)
            .single()
            .execute()
            .value
    }

    func updateProfile(_ update: ProfileUpdate) async throws {
        guard let userId = currentUserId else { throw AuthError.notAuthenticated }
        try await client.from("profiles")
            .update(update)
            .eq("id", value: userId.uuidString)
            .execute()
    }
}

// MARK: - Models

struct Profile: Codable {
    let id: UUID
    var age: Int?
    var screenTimeHours: Double?
    var selectedHabits: [String]?
    var tier: String
    var onboardingComplete: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case age
        case screenTimeHours = "screen_time_hours"
        case selectedHabits = "selected_habits"
        case tier
        case onboardingComplete = "onboarding_complete"
    }
}

struct ProfileUpdate: Codable {
    var age: Int?
    var screenTimeHours: Double?
    var selectedHabits: [String]?
    var onboardingComplete: Bool?
    var tier: String?

    enum CodingKeys: String, CodingKey {
        case age
        case screenTimeHours = "screen_time_hours"
        case selectedHabits = "selected_habits"
        case onboardingComplete = "onboarding_complete"
        case tier
    }
}

// MARK: - Errors

enum AuthError: LocalizedError {
    case notAuthenticated

    var errorDescription: String? {
        switch self {
        case .notAuthenticated: return "User is not authenticated"
        }
    }
}
