import SwiftUI
import RevenueCatUI

struct OnboardingPaywallView: View {
    let viewModel: OnboardingViewModel
    @State private var contentVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            if let offering = SubscriptionService.shared.proOffering {
                PaywallView(offering: offering)
                    .onPurchaseCompleted { _ in
                        HapticService.notification(.success)
                        viewModel.completeOnboarding()
                    }
                    .onRestoreCompleted { _ in
                        HapticService.notification(.success)
                        viewModel.completeOnboarding()
                    }
                    .opacity(contentVisible ? 1 : 0)
            } else {
                ProgressView()
                    .frame(maxHeight: .infinity)
            }

            // Skip / continue button for users who don't want to subscribe yet
            Button(action: { viewModel.completeOnboarding() }) {
                Text("Continue with Free")
                    .font(.delaySubheadline)
                    .foregroundStyle(DelayTheme.Colors.textSecondary)
                    .padding(.vertical, DelayTheme.Spacing.sm)
            }
        }
        .onAppear {
            if reduceMotion {
                contentVisible = true
                return
            }
            withAnimation(.easeOut(duration: 0.5)) { contentVisible = true }
        }
    }
}
