import SwiftUI

struct BlockOverlay: View {
    let blockState: BlockState
    let onUnlock: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            // Dim background — solid dark charcoal
            DelayTheme.Colors.primary
                .opacity(0.95)
                .ignoresSafeArea()

            if blockState == .unlockSuccess {
                // Achievement screen
                achievementView
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            } else {
                // Blocked state
                blockedView
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: blockState)
    }

    // MARK: - Blocked View

    private var blockedView: some View {
        VStack(spacing: 24) {
            Spacer()

            // Strategy illustration — locked state
            Image("strategy")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: 220)

            VStack(spacing: 8) {
                Text("You're now focused")
                    .font(.delayTitle)
                    .foregroundStyle(DelayTheme.Colors.primaryInverse)

                Text("Complete your goals to unlock")
                    .font(.delayBody)
                    .foregroundStyle(DelayTheme.Colors.primaryInverse.opacity(0.7))
            }

            Spacer()

            Button(action: onUnlock) {
                Text("Unlock now")
                    .font(.delayHeadline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(.white.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
                    .overlay(
                        RoundedRectangle(cornerRadius: DelayTheme.Radius.medium)
                            .stroke(.white.opacity(0.3), lineWidth: 1)
                    )
            }
            .padding(.horizontal, DelayTheme.Spacing.lg)
            .padding(.bottom, DelayTheme.Spacing.xxl)
        }
    }

    // MARK: - Achievement View

    private var achievementView: some View {
        VStack(spacing: 32) {
            Spacer()

            // Achievement illustration — unlocked state
            Image("achievement")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: 260)

            VStack(spacing: 10) {
                Text("Unlocked!")
                    .font(.delayDisplay)
                    .foregroundStyle(DelayTheme.Colors.primaryInverse)

                Text("Great work completing your goals")
                    .font(.delayBody)
                    .foregroundStyle(DelayTheme.Colors.primaryInverse.opacity(0.7))
            }

            Spacer()

            // Dismiss button — user taps to close
            Button(action: onDismiss) {
                Text("Done")
                    .font(.delayHeadline)
                    .foregroundStyle(DelayTheme.Colors.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
            }
            .padding(.horizontal, DelayTheme.Spacing.lg)
            .padding(.bottom, DelayTheme.Spacing.xxl)
        }
    }

}

#Preview("Blocked") {
    BlockOverlay(blockState: .blocked, onUnlock: {}, onDismiss: {})
}

#Preview("Unlock Success") {
    BlockOverlay(blockState: .unlockSuccess, onUnlock: {}, onDismiss: {})
}
