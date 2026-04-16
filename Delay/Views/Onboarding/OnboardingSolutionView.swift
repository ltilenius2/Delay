import SwiftUI

struct OnboardingSolutionView: View {
    let viewModel: OnboardingViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Current highlight phase (0 = all grey, 1..7 = progressive highlight)
    @State private var phase = 0
    @State private var buttonVisible = false

    private var savedYears: Int { Int(round(viewModel.yearsSaved)) }

    // Two tiers: bold serif for key stats, italic serif for everything else
    private let boldFont: Font = .system(size: 42, weight: .bold, design: .serif)
    private let bodyFont: Font = .system(.largeTitle, design: .serif).italic()
    private let dimColor = DelayTheme.Colors.textSecondary.opacity(0.25)

    /// Rasterize the Logo SVG at a fixed point size so it actually respects
    /// inline sizing (the vector SVG ignores Text(Image) font constraints).
    private var inlineLogoImage: Image {
        let pointSize: CGFloat = 32
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: pointSize, height: pointSize))
        let uiImage = renderer.image { _ in
            UIImage(named: "Logo")?.draw(in: CGRect(x: 0, y: 0, width: pointSize, height: pointSize))
        }
        return Image(uiImage: uiImage)
    }

    private func color(at step: Int, active: Color = DelayTheme.Colors.textPrimary) -> Color {
        phase >= step ? active : dimColor
    }

    private var paragraph: Text {
        Text(inlineLogoImage)
            .baselineOffset(-4)
        +
        Text(" Delay ")
            .font(bodyFont)
            .foregroundStyle(color(at: 1))
        +
        Text("can help you save ")
            .font(bodyFont)
            .foregroundStyle(color(at: 2))
        +
        Text("\(savedYears) years")
            .font(boldFont)
            .foregroundStyle(color(at: 3, active: DelayTheme.Colors.primary))
        +
        Text(" of your life ")
            .font(bodyFont)
            .foregroundStyle(color(at: 3))
        +
        Text("by cutting screen time from ")
            .font(bodyFont)
            .foregroundStyle(color(at: 4))
        +
        Text("\(Int(viewModel.screenTimeHours)) hours")
            .font(boldFont)
            .strikethrough(phase >= 6, color: DelayTheme.Colors.textSecondary)
            .foregroundStyle(
                phase >= 6
                    ? DelayTheme.Colors.textSecondary.opacity(0.4)
                    : color(at: 5)
            )
        +
        Text(" to ")
            .font(bodyFont)
            .foregroundStyle(color(at: 7))
        +
        Text("\(Int(viewModel.targetHours)) hours a day.")
            .font(boldFont)
            .foregroundStyle(color(at: 7, active: DelayTheme.Colors.primary))
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            paragraph
                .multilineTextAlignment(.center)
                .padding(.horizontal, DelayTheme.Spacing.lg)

            Spacer()

            Button(action: { viewModel.advance() }) {
                Text("Continue")
                    .delayPrimaryButton()
            }
            .padding(.horizontal, DelayTheme.Spacing.lg)
            .padding(.bottom, DelayTheme.Spacing.xl)
            .opacity(buttonVisible ? 1 : 0)
            .offset(y: buttonVisible ? 0 : 8)
            .animation(.easeOut(duration: 0.35), value: buttonVisible)
        }
        .task { await runSequence() }
    }

    @MainActor
    private func runSequence() async {
        guard !reduceMotion else {
            phase = 7
            buttonVisible = true
            return
        }

        // "Delay"
        withAnimation(.easeInOut(duration: 0.6)) { phase = 1 }
        try? await Task.sleep(for: .seconds(0.45))

        // "can help you save" — flows right into next
        withAnimation(.easeInOut(duration: 0.6)) { phase = 2 }
        try? await Task.sleep(for: .seconds(0.3))

        // "12 years of your life" — hero moment, slow blend + breathe
        withAnimation(.easeInOut(duration: 0.8)) { phase = 3 }
        try? await Task.sleep(for: .seconds(1.1))

        // "by cutting screen time from" — flows into next
        withAnimation(.easeInOut(duration: 0.6)) { phase = 4 }
        try? await Task.sleep(for: .seconds(0.3))

        // "6 hours"
        withAnimation(.easeInOut(duration: 0.6)) { phase = 5 }
        try? await Task.sleep(for: .seconds(0.6))

        // Strikethrough
        withAnimation(.easeInOut(duration: 0.5)) { phase = 6 }
        try? await Task.sleep(for: .seconds(0.45))

        // "to 2 hours a day."
        withAnimation(.easeInOut(duration: 0.6)) { phase = 7 }
        try? await Task.sleep(for: .seconds(0.5))

        // Continue button
        withAnimation(.easeInOut(duration: 0.5)) { buttonVisible = true }
    }
}
