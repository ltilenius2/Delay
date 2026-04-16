import SwiftUI
import RevenueCatUI

struct ContentView: View {
    @State private var showSettings = false
    @State private var viewModel = HomeViewModel()
    @State private var onboardingViewModel = OnboardingViewModel()

    private var supabase: SupabaseService { .shared }

    var body: some View {
        ZStack {
            if !supabase.isAuthenticated && !onboardingViewModel.isOnboardingComplete {
                // Not authenticated and not onboarded → show onboarding
                OnboardingContainerView(viewModel: onboardingViewModel)
                    .transition(.opacity)
            } else if supabase.isAuthenticated && !onboardingViewModel.isOnboardingComplete {
                // Authenticated but not onboarded → continue onboarding
                OnboardingContainerView(viewModel: onboardingViewModel)
                    .transition(.opacity)
            } else {
                // Authenticated + onboarded, OR skipped auth + onboarded → main app
                mainApp
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.5), value: onboardingViewModel.isOnboardingComplete)
        .animation(.easeOut(duration: 0.5), value: supabase.isAuthenticated)
        .task {
            // Load data when main app is shown
            if onboardingViewModel.isOnboardingComplete {
                await viewModel.loadData()
            }
        }
        .onChange(of: onboardingViewModel.isOnboardingComplete) { _, complete in
            if complete {
                Task { await viewModel.loadData() }
            }
        }
    }

    private var mainApp: some View {
        HomeView(viewModel: viewModel, showSettings: $showSettings)
            .sheet(isPresented: $showSettings) {
                NavigationStack {
                    SettingsView()
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Done") { showSettings = false }
                                    .font(.delayHeadline)
                                    .foregroundStyle(DelayTheme.Colors.textPrimary)
                            }
                        }
                }
            }
            .fullScreenCover(isPresented: $viewModel.showFocusFlow) {
                FocusFlowContainer(viewModel: viewModel)
            }
    }
}

// MARK: - Focus Flow Container

struct FocusFlowContainer: View {
    @Bindable var viewModel: HomeViewModel

    var body: some View {
        ZStack {
            switch viewModel.focusFlowPhase {
            case .goalEntry:
                GoalEntryView(viewModel: viewModel)
                    .transition(.opacity)

            case .lockScreen:
                FocusLockScreen(viewModel: viewModel)
                    .transition(.opacity)

            case .camera:
                ZStack {
                    CameraOverlay(
                        focusName: viewModel.dailyGoal,
                        onCapture: { image in
                            Task { await viewModel.photoCaptured(image: image) }
                        },
                        onCancel: { viewModel.cancelCamera() }
                    )

                    // Verifying overlay
                    if viewModel.isVerifying {
                        VerifyingOverlay()
                    }

                    // Denied overlay
                    if viewModel.blockState == .unlockDenied {
                        DeniedOverlay(errorMessage: viewModel.verificationError)
                    }
                }
                .transition(.opacity)

            case .unlockSuccess:
                UnlockSuccessView(viewModel: viewModel)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: viewModel.focusFlowPhase)

        // Paywall for upgrade prompts
        .sheet(isPresented: $viewModel.showPaywall) {
            if let offering = SubscriptionService.shared.proOffering {
                PaywallView(offering: offering)
                    .onPurchaseCompleted { _ in
                        viewModel.showPaywall = false
                        Task { await viewModel.loadData() }
                    }
                    .onRestoreCompleted { _ in
                        viewModel.showPaywall = false
                        Task { await viewModel.loadData() }
                    }
            } else {
                ProgressView()
            }
        }
    }
}

// MARK: - Verifying Overlay

struct VerifyingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: DelayTheme.Spacing.lg) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)

                Text("Checking your photo...")
                    .font(.delayHeadline)
                    .foregroundStyle(.white)
            }
        }
        .transition(.opacity)
    }
}

// MARK: - Denied Overlay

struct DeniedOverlay: View {
    let errorMessage: String?

    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: DelayTheme.Spacing.md) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.red)

                Text("Not quite!")
                    .font(.delayHeadline)
                    .foregroundStyle(.white)

                Text(errorMessage ?? "Your photo didn't match your goal. Try again!")
                    .font(.delayBody)
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, DelayTheme.Spacing.xl)
            }
        }
        .transition(.opacity)
    }
}

#Preview {
    ContentView()
}
