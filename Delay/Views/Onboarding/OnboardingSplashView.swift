import SwiftUI

struct OnboardingSplashView: View {
    let viewModel: OnboardingViewModel
    @State private var logoVisible = false
    @State private var titleVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: DelayTheme.Spacing.lg) {
            Spacer()

            AppIconView(size: 120)
                .opacity(logoVisible ? 1 : 0)
                .scaleEffect(logoVisible ? 1 : 0.8)

            Text("Delay")
                .font(.delayDisplay)
                .foregroundStyle(DelayTheme.Colors.textPrimary)
                .opacity(titleVisible ? 1 : 0)
                .offset(y: titleVisible ? 0 : 10)

            Spacer()
        }
        .task {
            if reduceMotion {
                logoVisible = true
                titleVisible = true
            } else {
                withAnimation(.easeOut(duration: 0.7)) {
                    logoVisible = true
                }
                withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                    titleVisible = true
                }
            }

            try? await Task.sleep(for: .seconds(2.0))
            viewModel.advance()
        }
    }
}
