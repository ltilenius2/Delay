import SwiftUI
import FamilyControls

struct OnboardingScreenTimePermissionView: View {
    var viewModel: OnboardingViewModel
    @State private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var screenTimeService: ScreenTimeService { .shared }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: DelayTheme.Spacing.lg) {
                Image(systemName: "hourglass")
                    .font(.system(size: 56, weight: .light))
                    .foregroundStyle(DelayTheme.Colors.primary)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 12)

                VStack(spacing: DelayTheme.Spacing.sm) {
                    Text("Screen Time Access")
                        .font(.delayLargeTitle)
                        .foregroundStyle(DelayTheme.Colors.textPrimary)
                        .multilineTextAlignment(.center)

                    Text("Delay needs Screen Time access to block distracting apps during your focus sessions.")
                        .font(.delayBody)
                        .foregroundStyle(DelayTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, DelayTheme.Spacing.xl)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)
            }

            Spacer()

            VStack(spacing: DelayTheme.Spacing.md) {
                if screenTimeService.authorizationStatus == .approved {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Access granted")
                            .font(.delayHeadline)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)
                    }
                    .padding(.bottom, DelayTheme.Spacing.sm)
                }

                Button(action: {
                    if screenTimeService.authorizationStatus == .approved {
                        viewModel.advance()
                    } else {
                        Task {
                            await viewModel.requestScreenTimeAccess()
                            // Auto-advance if approved
                            if screenTimeService.authorizationStatus == .approved {
                                viewModel.advance()
                            }
                        }
                    }
                }) {
                    Text(screenTimeService.authorizationStatus == .approved ? "Continue" : "Grant Access")
                        .delayPrimaryButton()
                }

                if screenTimeService.authorizationStatus != .approved {
                    Button(action: { viewModel.advance() }) {
                        Text("Skip for now")
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textSecondary)
                    }
                }
            }
            .padding(.horizontal, DelayTheme.Spacing.lg)
            .padding(.bottom, DelayTheme.Spacing.xl)
        }
        .onAppear {
            guard !reduceMotion else { appeared = true; return }
            withAnimation(.easeOut(duration: 0.6).delay(0.1)) { appeared = true }
        }
    }
}
