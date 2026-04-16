import SwiftUI
import AuthenticationServices
import CryptoKit
import FamilyControls

enum OnboardingPhase: Int, CaseIterable, Equatable {
    case splash
    case age
    case calculation
    case solution
    case login
    case screenTimePermission
    case appSelection
    case paywall
}

@Observable
@MainActor
final class OnboardingViewModel {
    var currentPhase: OnboardingPhase = .splash
    var userAge: Int = 25
    var screenTimeHours: Double = 6.0
    var isOnboardingComplete = false

    // Auth state
    var isAuthenticating = false
    var authError: String?
    var showEmailFields = false
    var isSignUp = true
    var email = ""
    var password = ""

    // Focus app selection
    var focusSelection = FamilyActivitySelection()

    // Apple Sign-In nonce
    private var currentNonce: String?

    private let persistence = PersistenceService.shared
    private var supabase: SupabaseService { .shared }
    private var screenTimeService: ScreenTimeService { .shared }

    static let ageRange = 13...80

    static let availableHabits: [(name: String, icon: String)] = [
        ("Reduce screen time", "hourglass"),
        ("Stop doomscrolling", "arrow.down.circle"),
        ("Sleep better", "moon.fill"),
        ("Be more present", "eye"),
        ("Break phone addiction", "iphone.slash"),
        ("Improve focus", "scope"),
    ]

    var selectedHabits: Set<String> = []

    init() {
        isOnboardingComplete = persistence.onboardingComplete
    }

    func toggleHabit(_ name: String) {
        HapticService.selection()
        if selectedHabits.contains(name) {
            selectedHabits.remove(name)
        } else {
            selectedHabits.insert(name)
        }
    }

    // Remaining phone-accessible years: assume phone use from now until ~80
    private var remainingPhoneYears: Double {
        Double(max(0, 80 - userAge))
    }

    var yearsOnPhone: Double {
        screenTimeHours * 365.25 * remainingPhoneYears / 8766.0
    }

    var targetHours: Double { 2.0 }

    var yearsSaved: Double {
        max(0, (screenTimeHours - targetHours) * 365.25 * remainingPhoneYears / 8766.0)
    }

    func advance() {
        guard let next = OnboardingPhase(rawValue: currentPhase.rawValue + 1) else {
            completeOnboarding()
            return
        }
        HapticService.impact(.light)
        currentPhase = next
    }

    func requestScreenTimeAccess() async {
        await screenTimeService.requestAuthorization()
    }

    var hasFocusAppsSelected: Bool {
        !focusSelection.applicationTokens.isEmpty ||
        !focusSelection.categoryTokens.isEmpty ||
        !focusSelection.webDomainTokens.isEmpty
    }

    func completeOnboarding() {
        // Save focus app selection
        if hasFocusAppsSelected {
            screenTimeService.saveFocusSelection(focusSelection)
        }

        isOnboardingComplete = true
        persistence.onboardingComplete = true

        // Sync onboarding data to Supabase profile
        Task {
            try? await supabase.updateProfile(ProfileUpdate(
                age: userAge,
                screenTimeHours: screenTimeHours,
                selectedHabits: Array(selectedHabits),
                onboardingComplete: true
            ))
        }
    }

    // MARK: - Apple Sign-In

    /// Generates a nonce and returns an ASAuthorizationAppleIDRequest
    func prepareAppleSignIn() -> ASAuthorizationAppleIDRequest {
        let nonce = randomNonceString()
        currentNonce = nonce

        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.email, .fullName]
        request.nonce = sha256(nonce)
        return request
    }

    func handleAppleSignIn(result: Result<ASAuthorization, Error>) async {
        isAuthenticating = true
        authError = nil

        do {
            guard case .success(let authorization) = result,
                  let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let identityTokenData = credential.identityToken,
                  let idToken = String(data: identityTokenData, encoding: .utf8),
                  let nonce = currentNonce else {
                throw NSError(domain: "AppleSignIn", code: -1, userInfo: [
                    NSLocalizedDescriptionKey: "Failed to get Apple credentials"
                ])
            }

            try await supabase.signInWithApple(idToken: idToken, nonce: nonce)
            isAuthenticating = false
            advance() // Move to paywall phase
        } catch {
            isAuthenticating = false
            authError = error.localizedDescription
        }
    }

    // MARK: - Email Auth

    func signInWithEmail() async {
        guard !email.isEmpty, !password.isEmpty else {
            authError = "Please enter your email and password."
            return
        }

        isAuthenticating = true
        authError = nil

        if isSignUp {
            // Sign up first, then auto-sign-in
            do {
                try await supabase.signUp(email: email, password: password)
                // Auto-sign-in after sign up (skips email verification requirement)
                try await supabase.signInWithEmail(email: email, password: password)
                isAuthenticating = false
                advance()
            } catch {
                // If sign up fails (account may exist), try sign in
                do {
                    try await supabase.signInWithEmail(email: email, password: password)
                    isAuthenticating = false
                    advance()
                } catch let signInError {
                    isAuthenticating = false
                    authError = signInError.localizedDescription
                }
            }
        } else {
            // Sign in first, fall back to sign up
            do {
                try await supabase.signInWithEmail(email: email, password: password)
                isAuthenticating = false
                advance()
            } catch {
                do {
                    try await supabase.signUp(email: email, password: password)
                    try await supabase.signInWithEmail(email: email, password: password)
                    isAuthenticating = false
                    advance()
                } catch let signUpError {
                    isAuthenticating = false
                    authError = signUpError.localizedDescription
                }
            }
        }
    }

    func skipAuth() {
        advance()
    }

    // MARK: - Nonce Helpers

    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        _ = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        return String(randomBytes.map { charset[Int($0) % charset.count] })
    }

    private func sha256(_ input: String) -> String {
        let data = Data(input.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
}
