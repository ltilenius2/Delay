import SwiftUI
import FamilyControls

struct OnboardingAppSelectionView: View {
    @Bindable var viewModel: OnboardingViewModel
    @State private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var screenTimeService: ScreenTimeService { .shared }

    private var selectionCount: Int {
        viewModel.focusSelection.applicationTokens.count +
        viewModel.focusSelection.categoryTokens.count
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: DelayTheme.Spacing.sm) {
                Text("Choose your distractions")
                    .font(.delayLargeTitle)
                    .foregroundStyle(DelayTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Select the apps you want blocked during focus sessions.")
                    .font(.delayBody)
                    .foregroundStyle(DelayTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, DelayTheme.Spacing.lg)
            }
            .padding(.top, DelayTheme.Spacing.lg)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)

            if screenTimeService.authorizationStatus == .approved {
                FamilyActivityPicker(selection: $viewModel.focusSelection)
                    .padding(.top, DelayTheme.Spacing.md)
                    .padding(.horizontal, DelayTheme.Spacing.md)
                    .opacity(appeared ? 1 : 0)

                if selectionCount > 0 {
                    Text("\(selectionCount) app\(selectionCount == 1 ? "" : "s") selected")
                        .font(.delayCaption)
                        .foregroundStyle(DelayTheme.Colors.primary)
                        .padding(.top, DelayTheme.Spacing.sm)
                }
            } else {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: 36))
                        .foregroundStyle(DelayTheme.Colors.textTertiary)

                    Text("Screen Time access is needed to select apps.")
                        .font(.delayBody)
                        .foregroundStyle(DelayTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)

                    Button {
                        Task { await viewModel.requestScreenTimeAccess() }
                    } label: {
                        Text("Grant Access")
                            .font(.delayHeadline)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 10)
                            .background(DelayTheme.Colors.primary)
                            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))
                    }
                }
                Spacer()
            }

            VStack(spacing: DelayTheme.Spacing.md) {
                Button(action: { viewModel.advance() }) {
                    Text("Continue")
                        .delayPrimaryButton()
                }
                .disabled(!viewModel.hasFocusAppsSelected && screenTimeService.authorizationStatus == .approved)
                .opacity(viewModel.hasFocusAppsSelected || screenTimeService.authorizationStatus != .approved ? 1 : 0.4)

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
