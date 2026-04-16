import SwiftUI

struct UnlockSuccessView: View {
    @Bindable var viewModel: HomeViewModel

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Trophy illustration
                Image("trophy")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 120)
                    .scaleEffect(viewModel.flameAppeared ? 1.0 : 0.3)
                    .opacity(viewModel.flameAppeared ? 1 : 0)
                    .phaseAnimator(
                        [false, true],
                        trigger: viewModel.streakSubtitleVisible
                    ) { content, phase in
                        content
                            .scaleEffect(phase ? 1.04 : 1.0)
                    } animation: { _ in
                        .easeInOut(duration: 2.0)
                    }

                Spacer().frame(height: DelayTheme.Spacing.md)

                // Streak counter
                VStack(spacing: 2) {
                    Text("\(viewModel.displayedStreak)")
                        .font(.system(size: 72, weight: .bold, design: .serif))
                        .foregroundStyle(DelayTheme.Colors.textPrimary)
                        .contentTransition(.numericText(value: Double(viewModel.displayedStreak)))
                        .animation(.spring(response: 0.6, dampingFraction: 0.72), value: viewModel.displayedStreak)

                    Text("DAY STREAK")
                        .font(.delaySubheadline)
                        .tracking(1.4)
                        .foregroundStyle(DelayTheme.Colors.textPrimary)
                        .opacity(viewModel.streakLabelVisible ? 1 : 0)
                        .offset(y: viewModel.streakLabelVisible ? 0 : 8)
                }

                Spacer().frame(height: DelayTheme.Spacing.lg)

                // Subtitle
                Text("Keep it going!")
                    .font(.delayBody)
                    .foregroundStyle(DelayTheme.Colors.textPrimary.opacity(0.5))
                    .opacity(viewModel.streakSubtitleVisible ? 1 : 0)
                    .offset(y: viewModel.streakSubtitleVisible ? 0 : 6)

                Spacer()

                // Done button
                Button(action: { viewModel.finishFocusFlow() }) {
                    Text("Done")
                        .delayPrimaryButton()
                }
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.bottom, DelayTheme.Spacing.lg)
                .opacity(viewModel.streakSubtitleVisible ? 1 : 0)
            }
        }
    }
}

#Preview {
    let vm = HomeViewModel()
    vm.flameAppeared = true
    vm.streakLabelVisible = true
    vm.streakSubtitleVisible = true
    vm.displayedStreak = 7
    return UnlockSuccessView(viewModel: vm)
}
