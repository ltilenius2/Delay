import SwiftUI

struct OnboardingCalculationView: View {
    let viewModel: OnboardingViewModel
    @State private var imageVisible = false
    @State private var loadingProgress: CGFloat = 0
    @State private var statusText = "Analyzing your habits..."
    @State private var showResult = false
    @State private var displayNumber = 0
    @State private var numberRevealed = false
    @State private var showDetails = false
    @State private var buttonVisible = false
    @State private var isFloating = false
    @State private var shimmerOffset: CGFloat = -1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var targetYears: Int { Int(round(viewModel.yearsOnPhone)) }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            if !showResult {
                // Loading phase: floating image + shimmer progress bar
                VStack(spacing: DelayTheme.Spacing.xl) {
                    Image("headache")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 200, height: 200)
                        .opacity(imageVisible ? 1 : 0)
                        .scaleEffect(imageVisible ? 1 : 0.9)
                        .offset(y: isFloating ? -6 : 6)

                    VStack(spacing: 12) {
                        // Progress bar with shimmer
                        GeometryReader { geo in
                            let fillWidth = geo.size.width * loadingProgress

                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(DelayTheme.Colors.border.opacity(0.4))
                                    .frame(height: 8)

                                RoundedRectangle(cornerRadius: 6)
                                    .fill(DelayTheme.Colors.primary)
                                    .frame(width: fillWidth, height: 8)
                                    .overlay(
                                        // Shimmer highlight
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(
                                                LinearGradient(
                                                    colors: [
                                                        .white.opacity(0),
                                                        .white.opacity(0.3),
                                                        .white.opacity(0),
                                                    ],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                            .frame(width: 40)
                                            .offset(x: fillWidth * shimmerOffset)
                                            .clipShape(RoundedRectangle(cornerRadius: 6))
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                            }
                        }
                        .frame(height: 8)
                        .padding(.horizontal, DelayTheme.Spacing.xxl)

                        Text(statusText)
                            .font(.delayCallout)
                            .foregroundStyle(DelayTheme.Colors.textSecondary)
                            .animation(.easeInOut(duration: 0.3), value: statusText)
                    }
                }
                .transition(.opacity)
            }

            if showResult {
                // Result phase: number reveal
                VStack(spacing: DelayTheme.Spacing.md) {
                    Image("headache")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 120, height: 120)
                        .opacity(0.5)

                    Text("\(displayNumber)")
                        .font(.system(size: 96, weight: .bold, design: .serif))
                        .foregroundStyle(
                            numberRevealed
                                ? DelayTheme.Colors.primary
                                : DelayTheme.Colors.textPrimary
                        )
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(displayNumber)))
                        .scaleEffect(numberRevealed ? 1.0 : 0.95)

                    if showDetails {
                        VStack(spacing: DelayTheme.Spacing.sm) {
                            Text("years")
                                .font(.delayTitle)
                                .foregroundStyle(DelayTheme.Colors.textPrimary)

                            Text("That's how much of your life\nyou'll spend on your phone.")
                                .font(.delayBody)
                                .foregroundStyle(DelayTheme.Colors.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .transition(.opacity.combined(with: .offset(y: 8)))
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }

            Spacer()

            if showDetails {
                Button(action: { viewModel.advance() }) {
                    Text("Continue")
                        .delayPrimaryButton()
                }
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.bottom, DelayTheme.Spacing.xl)
                .opacity(buttonVisible ? 1 : 0)
                .offset(y: buttonVisible ? 0 : 10)
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.5), value: showResult)
        .animation(.easeOut(duration: 0.5), value: showDetails)
        .animation(.easeOut(duration: 0.3), value: numberRevealed)
        .animation(.easeOut(duration: 0.3), value: buttonVisible)
        .task { await runSequence() }
    }

    @MainActor
    private func runSequence() async {
        guard !reduceMotion else {
            imageVisible = true
            loadingProgress = 1.0
            showResult = true
            displayNumber = targetYears
            numberRevealed = true
            showDetails = true
            buttonVisible = true
            return
        }

        // Phase 1: Fade in image
        withAnimation(.easeOut(duration: 0.5)) { imageVisible = true }
        try? await Task.sleep(for: .seconds(0.3))

        // Start gentle floating animation
        startFloating()

        // Start shimmer loop
        startShimmer()

        // Phase 2: Animate loading bar with status updates
        let steps = 60
        for i in 0...steps {
            if Task.isCancelled { return }
            let progress = Double(i) / Double(steps)

            withAnimation(.linear(duration: 0.04)) {
                loadingProgress = progress
            }

            if i == Int(Double(steps) * 0.3) {
                statusText = "Calculating screen time impact..."
            } else if i == Int(Double(steps) * 0.65) {
                statusText = "Crunching the numbers..."
            } else if i == Int(Double(steps) * 0.9) {
                statusText = "Almost there..."
            }

            // Variable speed: fast start, slow in middle, fast finish
            let delay: Double
            if progress < 0.3 {
                delay = 0.025
            } else if progress < 0.7 {
                delay = 0.055
            } else {
                delay = 0.03
            }
            try? await Task.sleep(for: .seconds(delay))
        }

        try? await Task.sleep(for: .seconds(0.4))

        // Phase 3: Transition to result
        showResult = true
        try? await Task.sleep(for: .seconds(0.4))

        // Count up from 1 to the target number
        let total = max(1, targetYears)
        for n in 1...total {
            if Task.isCancelled { return }
            displayNumber = n
            // Start fast, slow down near the end
            let progress = Double(n) / Double(total)
            let interval: Double
            if progress < 0.6 {
                interval = 0.03
            } else if progress < 0.85 {
                interval = 0.06
            } else {
                interval = 0.1
            }
            try? await Task.sleep(for: .seconds(interval))
        }
        numberRevealed = true

        try? await Task.sleep(for: .seconds(0.4))
        showDetails = true

        try? await Task.sleep(for: .seconds(0.5))
        withAnimation(.easeOut(duration: 0.3)) { buttonVisible = true }
    }

    private func startFloating() {
        withAnimation(
            .easeInOut(duration: 2.5)
            .repeatForever(autoreverses: true)
        ) {
            isFloating = true
        }
    }

    private func startShimmer() {
        shimmerOffset = -1
        withAnimation(
            .linear(duration: 1.4)
            .repeatForever(autoreverses: false)
        ) {
            shimmerOffset = 1
        }
    }
}
