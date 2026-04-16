import SwiftUI

private struct Sticker: Identifiable {
    let id = UUID()
    let image: String
    let size: CGFloat
    let x: CGFloat      // fraction of screen width
    let y: CGFloat      // fraction of screen height
    let rotation: Double // degrees
    let opacity: Double
}

private let stickers: [Sticker] = [
    Sticker(image: "sticker-chart",     size: 58, x: -0.04, y: 0.05,  rotation: -12, opacity: 0.40),
    Sticker(image: "sticker-target",    size: 48, x: 0.35,  y: 0.08,  rotation: 10,  opacity: 0.36),
    Sticker(image: "sticker-mountain",  size: 54, x: 0.70,  y: 0.04,  rotation: -15, opacity: 0.38),
    Sticker(image: "sticker-stopwatch", size: 42, x: 1.04,  y: 0.07,  rotation: 18,  opacity: 0.35),

    Sticker(image: "sticker-mappin",    size: 46, x: 0.06,  y: 0.20,  rotation: 7,   opacity: 0.36),
    Sticker(image: "sticker-stopwatch", size: 50, x: 0.38,  y: 0.22,  rotation: -16, opacity: 0.38),
    Sticker(image: "sticker-chart",     size: 40, x: 0.68,  y: 0.19,  rotation: 14,  opacity: 0.34),
    Sticker(image: "sticker-target",    size: 52, x: 0.95,  y: 0.21,  rotation: -8,  opacity: 0.37),

    Sticker(image: "sticker-mountain",  size: 44, x: -0.02, y: 0.36,  rotation: 20,  opacity: 0.35),
    Sticker(image: "sticker-mappin",    size: 48, x: 0.22,  y: 0.38,  rotation: -10, opacity: 0.36),
    Sticker(image: "sticker-chart",     size: 54, x: 0.78,  y: 0.37,  rotation: -13, opacity: 0.38),
    Sticker(image: "sticker-stopwatch", size: 42, x: 1.02,  y: 0.40,  rotation: 8,   opacity: 0.34),

    Sticker(image: "sticker-target",    size: 46, x: 0.08,  y: 0.52,  rotation: -18, opacity: 0.36),
    Sticker(image: "sticker-mountain",  size: 50, x: 0.88,  y: 0.54,  rotation: 6,   opacity: 0.38),

    Sticker(image: "sticker-mappin",    size: 52, x: -0.03, y: 0.66,  rotation: 15,  opacity: 0.37),
    Sticker(image: "sticker-chart",     size: 44, x: 0.24,  y: 0.64,  rotation: -22, opacity: 0.35),
    Sticker(image: "sticker-stopwatch", size: 48, x: 0.76,  y: 0.65,  rotation: 11,  opacity: 0.38),
    Sticker(image: "sticker-target",    size: 40, x: 0.96,  y: 0.67,  rotation: -5,  opacity: 0.34),

    Sticker(image: "sticker-mountain",  size: 56, x: 0.10,  y: 0.78,  rotation: -7,  opacity: 0.38),
    Sticker(image: "sticker-mappin",    size: 42, x: 0.42,  y: 0.80,  rotation: 12,  opacity: 0.35),
    Sticker(image: "sticker-chart",     size: 46, x: 0.70,  y: 0.77,  rotation: -14, opacity: 0.37),
    Sticker(image: "sticker-stopwatch", size: 50, x: 1.03,  y: 0.79,  rotation: 9,   opacity: 0.36),

    Sticker(image: "sticker-target",    size: 48, x: -0.02, y: 0.92,  rotation: 16,  opacity: 0.38),
    Sticker(image: "sticker-mountain",  size: 44, x: 0.52,  y: 0.93,  rotation: -11, opacity: 0.36),
    Sticker(image: "sticker-mappin",    size: 52, x: 0.85,  y: 0.91,  rotation: 22,  opacity: 0.37),
]

struct FocusLockScreen: View {
    @Bindable var viewModel: HomeViewModel
    @State private var elapsed: TimeInterval = 0
    @State private var contentAppeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            DelayTheme.Colors.background
                .ignoresSafeArea()

            // Scattered sticker background with clear center circle
            GeometryReader { geo in
                let centerX = geo.size.width * 0.5
                let centerY = geo.size.height * 0.46
                let clearRadius: CGFloat = 90
                let fadeZone: CGFloat = 80
                let topCutoff: CGFloat = geo.size.height * 0.12
                let bottomCutoff: CGFloat = geo.size.height * 0.82

                ForEach(stickers) { sticker in
                    let sx = geo.size.width * sticker.x
                    let sy = geo.size.height * sticker.y
                    let dist = hypot(sx - centerX, sy - centerY)
                    let centerFade = min(1, max(0, (dist - clearRadius) / fadeZone))
                    let edgeVisible: Double = (sy > topCutoff && sy < bottomCutoff) ? 1 : 0
                    let fade = centerFade * edgeVisible

                    Image(sticker.image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: sticker.size, height: sticker.size)
                        .rotationEffect(.degrees(sticker.rotation))
                        .opacity(sticker.opacity * fade)
                        .position(x: sx, y: sy)
                }
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Timer section
                VStack(spacing: DelayTheme.Spacing.sm) {
                    Text("TIME FOCUSED")
                        .font(.delaySubheadline)
                        .tracking(1.4)
                        .foregroundStyle(DelayTheme.Colors.textSecondary)

                    Text(formattedTime)
                        .font(.system(size: 64, weight: .bold, design: .serif))
                        .foregroundStyle(DelayTheme.Colors.textPrimary)
                        .monospacedDigit()
                        .contentTransition(.numericText())

                    if !viewModel.dailyGoal.isEmpty {
                        Text(viewModel.dailyGoal)
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textSecondary)
                            .padding(.top, DelayTheme.Spacing.sm)
                    }
                }
                .opacity(contentAppeared ? 1 : 0)
                .offset(y: contentAppeared ? 0 : 12)

                Spacer()

                // Unlock button
                Button(action: { viewModel.requestUnlock() }) {
                    Text("Unlock")
                        .delayPrimaryButton()
                }
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .opacity(contentAppeared ? 1 : 0)

                // Emergency cancel
                Button(action: { viewModel.cancelFocusFlow() }) {
                    Text("Emergency")
                        .font(.system(size: 13))
                        .foregroundStyle(.red)
                }
                .padding(.top, DelayTheme.Spacing.sm)
                .padding(.bottom, DelayTheme.Spacing.lg)
                .opacity(contentAppeared ? 1 : 0)
            }
        }
        .onReceive(timer) { _ in
            guard let start = viewModel.focusStartDate else { return }
            elapsed = Date().timeIntervalSince(start)
        }
        .onAppear {
            if let start = viewModel.focusStartDate {
                elapsed = Date().timeIntervalSince(start)
            }
            guard !reduceMotion else {
                contentAppeared = true
                return
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) {
                contentAppeared = true
            }
        }
    }

    private var formattedTime: String {
        let total = Int(elapsed)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#Preview {
    let vm = HomeViewModel()
    vm.focusStartDate = Date().addingTimeInterval(-125)
    return FocusLockScreen(viewModel: vm)
}
