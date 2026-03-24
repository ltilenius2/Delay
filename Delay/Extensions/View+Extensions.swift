import SwiftUI

// MARK: - Delay View Modifiers

extension View {

    /// Card with subtle border on white background
    func delayCard() -> some View {
        self
            .padding(DelayTheme.Spacing.md)
            .background(DelayTheme.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: DelayTheme.Radius.medium)
                    .stroke(DelayTheme.Colors.border, lineWidth: 1)
            )
    }

    /// Primary button: sage green background, white text, full width
    func delayPrimaryButton() -> some View {
        self
            .font(.delayHeadline)
            .foregroundStyle(DelayTheme.Colors.primaryForeground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(DelayTheme.Colors.primary)
            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
    }

    /// Secondary button: neutral background, green text, full width
    func delaySecondaryButton() -> some View {
        self
            .font(.delayHeadline)
            .foregroundStyle(DelayTheme.Colors.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(DelayTheme.Colors.secondary)
            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
    }
}
