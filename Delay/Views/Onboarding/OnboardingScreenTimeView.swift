import SwiftUI

struct OnboardingScreenTimeView: View {
    @Bindable var viewModel: OnboardingViewModel
    @State private var titleVisible = false
    @State private var sliderVisible = false
    @State private var buttonVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader()

            Spacer()

            VStack(spacing: DelayTheme.Spacing.xxl) {
                Text("How much time\ndo you spend on\nyour phone?")
                    .font(.delayDisplay)
                    .foregroundStyle(DelayTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .opacity(titleVisible ? 1 : 0)
                    .offset(y: titleVisible ? 0 : 20)

                VStack(spacing: DelayTheme.Spacing.lg) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(Int(viewModel.screenTimeHours))")
                            .font(.system(size: 64, weight: .bold, design: .serif))
                            .foregroundStyle(DelayTheme.Colors.primary)
                            .contentTransition(.numericText(value: viewModel.screenTimeHours))
                            .animation(.easeOut(duration: 0.15), value: Int(viewModel.screenTimeHours))

                        Text(Int(viewModel.screenTimeHours) == 1 ? "hour" : "hours")
                            .font(.delayTitle)
                            .foregroundStyle(DelayTheme.Colors.textSecondary)
                    }

                    Slider(value: $viewModel.screenTimeHours, in: 1...14, step: 1)
                        .tint(DelayTheme.Colors.primary)
                        .padding(.horizontal, DelayTheme.Spacing.xl)

                    Text("per day")
                        .font(.delayBody)
                        .foregroundStyle(DelayTheme.Colors.textTertiary)
                }
                .opacity(sliderVisible ? 1 : 0)
                .offset(y: sliderVisible ? 0 : 15)
            }

            Spacer()

            Button(action: { viewModel.advance() }) {
                Text("Continue")
                    .delayPrimaryButton()
            }
            .padding(.horizontal, DelayTheme.Spacing.lg)
            .padding(.bottom, DelayTheme.Spacing.xl)
            .opacity(buttonVisible ? 1 : 0)
            .offset(y: buttonVisible ? 0 : 10)
        }
        .onAppear {
            if reduceMotion {
                titleVisible = true
                sliderVisible = true
                buttonVisible = true
                return
            }
            withAnimation(.easeOut(duration: 0.6)) { titleVisible = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.15)) { sliderVisible = true }
            withAnimation(.easeOut(duration: 0.4).delay(0.3)) { buttonVisible = true }
        }
    }
}
