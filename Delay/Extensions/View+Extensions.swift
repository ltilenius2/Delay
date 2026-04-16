import SwiftUI

// MARK: - Grid Gradient Background

/// A blue-to-white linear gradient with a white grid overlay
struct GridGradientBackground: View {
    var gridSpacing: CGFloat = 56
    var gridLineWidth: CGFloat = 0.5
    var gridOpacity: Double = 0.25

    var body: some View {
        ZStack {
            // Blue to white linear gradient (top to bottom)
            LinearGradient(
                colors: [
                    DelayTheme.Colors.backgroundGradient,
                    Color.white
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // White grid overlay
            GridPattern(spacing: gridSpacing, lineWidth: gridLineWidth)
                .stroke(Color.white, lineWidth: gridLineWidth)
                .opacity(gridOpacity)
        }
        .ignoresSafeArea()
    }
}

/// Draws a repeating grid pattern
struct GridPattern: Shape {
    var spacing: CGFloat
    var lineWidth: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Vertical lines
        var x = rect.minX
        while x <= rect.maxX {
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
            x += spacing
        }

        // Horizontal lines
        var y = rect.minY
        while y <= rect.maxY {
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
            y += spacing
        }

        return path
    }
}

// MARK: - Delay View Modifiers

extension View {

    /// Apply the grid gradient background to a view
    func delayGridBackground() -> some View {
        self.background(GridGradientBackground())
    }

    /// Card with subtle border on white background, elevated above grid background
    func delayCard() -> some View {
        self
            .padding(DelayTheme.Spacing.md)
            .background(DelayTheme.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    /// Primary button: orange background, white text, full width
    func delayPrimaryButton() -> some View {
        self
            .font(.delayHeadline)
            .foregroundStyle(DelayTheme.Colors.buttonForeground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(DelayTheme.Colors.button)
            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
    }

    /// Secondary button: neutral background, orange text, full width
    func delaySecondaryButton() -> some View {
        self
            .font(.delayHeadline)
            .foregroundStyle(DelayTheme.Colors.button)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(DelayTheme.Colors.secondary)
            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
    }
}
