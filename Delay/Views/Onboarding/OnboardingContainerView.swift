import SwiftUI

struct OnboardingContainerView: View {
    var viewModel: OnboardingViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            DelayTheme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header stays constant across all phases (except splash)
                if viewModel.currentPhase != .splash {
                    OnboardingHeader()
                }

                Group {
                    switch viewModel.currentPhase {
                    case .splash:
                        OnboardingSplashView(viewModel: viewModel)
                    case .age:
                        OnboardingAgeView(viewModel: viewModel)
                    case .calculation:
                        OnboardingCalculationView(viewModel: viewModel)
                    case .solution:
                        OnboardingSolutionView(viewModel: viewModel)
                    case .login:
                        OnboardingLoginView(viewModel: viewModel)
                    case .screenTimePermission:
                        OnboardingScreenTimePermissionView(viewModel: viewModel)
                    case .appSelection:
                        OnboardingAppSelectionView(viewModel: viewModel)
                    case .paywall:
                        OnboardingPaywallView(viewModel: viewModel)
                    }
                }
                .frame(maxHeight: .infinity)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(y: 16)),
                    removal: .opacity
                ))
            }
        }
        .animation(
            reduceMotion ? .none : .easeOut(duration: 0.45),
            value: viewModel.currentPhase
        )
    }
}

// MARK: - Onboarding Header

struct OnboardingHeader: View {
    var body: some View {
        HStack(spacing: 2) {
            AppIconView(size: 36)

            Text("Delay")
                .font(.delayBrand)
                .foregroundStyle(DelayTheme.Colors.textPrimary)

            Spacer()
        }
        .padding(.horizontal, DelayTheme.Spacing.lg)
        .padding(.top, DelayTheme.Spacing.sm)
    }
}
