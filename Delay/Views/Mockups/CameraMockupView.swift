import SwiftUI

// MARK: - Shared components for all camera mockup variants

/// App icon row without lock badges — shared across all variants
private struct MockupAppRow: View {
    var body: some View {
        HStack(spacing: 16) {
            MockupAppIcon(name: "Instagram", icon: "camera.fill", color: Color(hex: "E1306C"))
            MockupAppIcon(name: "TikTok", icon: "play.rectangle.fill", color: .white)
            MockupAppIcon(name: "Twitter", icon: "bubble.left.fill", color: Color(hex: "1DA1F2"))
            MockupAppIcon(name: "YouTube", icon: "play.fill", color: Color(hex: "FF0000"))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
        .background(DelayTheme.Colors.primary.opacity(0.15))
        .background(.ultraThinMaterial.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(DelayTheme.Colors.primary.opacity(0.2), lineWidth: 1)
        )
    }
}

struct MockupAppIcon: View {
    let name: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.12))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundStyle(color.opacity(0.8))
                )

            Text(name)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.6))
        }
    }
}

/// Goal pill — shared across all variants
private struct MockupGoalPill: View {
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "target")
                    .font(.system(size: 13, weight: .semibold))
                Text("Hit the gym")
                    .font(.delayHeadline)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(DelayTheme.Colors.primary.opacity(0.3))
            .background(.ultraThinMaterial.opacity(0.4))
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(DelayTheme.Colors.primary.opacity(0.5), lineWidth: 1)
            )

            Text("Take a photo to unlock")
                .font(.delayBody)
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(.top, 70)
    }
}

/// AI badge — shared across all variants
private struct MockupAIBadge: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "sparkles")
                .font(.system(size: 11, weight: .semibold))
            Text("AI will verify your photo")
                .font(.delayCaptionSmall)
                .fontWeight(.medium)
        }
        .foregroundStyle(DelayTheme.Colors.accent.opacity(0.8))
    }
}

/// Capture button — shared across all variants
private struct MockupCaptureButton: View {
    var body: some View {
        ZStack {
            Circle()
                .stroke(DelayTheme.Colors.primary.opacity(0.4), lineWidth: 3)
                .frame(width: 80, height: 80)

            Circle()
                .fill(.white)
                .frame(width: 66, height: 66)

            Circle()
                .fill(DelayTheme.Colors.primary)
                .frame(width: 62, height: 62)

            Image(systemName: "camera.fill")
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(.white)
        }
    }
}

// MARK: - Variant A: Dashed Border Frame

struct CameraMockupView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color(hex: "1A1A1A").ignoresSafeArea()

            VStack(spacing: 0) {
                MockupGoalPill()

                Spacer()

                // Dashed photo placeholder
                VStack(spacing: 16) {
                    Image("achievement")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 100)
                        .colorInvert()
                        .opacity(0.3)

                    Image(systemName: "camera.fill")
                        .font(.system(size: 32, weight: .light))
                        .foregroundStyle(DelayTheme.Colors.primary.opacity(0.7))

                    Text("Your photo here")
                        .font(.delaySubheadline)
                        .foregroundStyle(.white.opacity(0.5))
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(4/3, contentMode: .fit)
                .padding(.horizontal, 32)
                .background(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.large)
                        .fill(DelayTheme.Colors.primary.opacity(0.05))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.large)
                        .strokeBorder(
                            DelayTheme.Colors.primary.opacity(0.5),
                            style: StrokeStyle(lineWidth: 2, dash: [8, 4])
                        )
                )
                .padding(.horizontal, 24)

                Spacer()

                // Bottom section
                VStack(spacing: 24) {
                    MockupAppRow()
                    MockupAIBadge()
                    MockupCaptureButton()
                }
                .padding(.bottom, 50)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden(true)
        .ignoresSafeArea()
        .onTapGesture(count: 2) { dismiss() }
    }
}

// MARK: - Variant B: Solid Card with Illustration

struct CameraMockupViewB: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color(hex: "1A1A1A").ignoresSafeArea()

            VStack(spacing: 0) {
                MockupGoalPill()

                Spacer()

                // Solid card with illustration
                VStack(spacing: 20) {
                    Image("achievement")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 120)
                        .colorInvert()
                        .opacity(0.6)

                    HStack(spacing: 10) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 20, weight: .medium))
                        Text("Take a photo here")
                            .font(.delayHeadline)
                    }
                    .foregroundStyle(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.large)
                        .fill(DelayTheme.Colors.primary.opacity(0.15))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.large)
                        .stroke(DelayTheme.Colors.primary.opacity(0.3), lineWidth: 1.5)
                )
                .padding(.horizontal, 24)

                Spacer()

                // Bottom section
                VStack(spacing: 24) {
                    MockupAppRow()
                    MockupAIBadge()
                    MockupCaptureButton()
                }
                .padding(.bottom, 50)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden(true)
        .ignoresSafeArea()
        .onTapGesture(count: 2) { dismiss() }
    }
}

// MARK: - Variant C: Viewfinder Corners

struct CameraMockupViewC: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color(hex: "1A1A1A").ignoresSafeArea()

            VStack(spacing: 0) {
                MockupGoalPill()

                Spacer()

                // Viewfinder area with corner brackets
                ZStack {
                    // Corner brackets
                    ViewfinderCorners()
                        .stroke(DelayTheme.Colors.primary.opacity(0.7), lineWidth: 2.5)

                    VStack(spacing: 16) {
                        Image("achievement")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(height: 80)
                            .colorInvert()
                            .opacity(0.2)

                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 36, weight: .ultraLight))
                            .foregroundStyle(DelayTheme.Colors.primary.opacity(0.6))

                        Text("Snap your photo")
                            .font(.delaySubheadline)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
                .aspectRatio(4/3, contentMode: .fit)
                .padding(.horizontal, 32)

                Spacer()

                // Bottom section
                VStack(spacing: 24) {
                    MockupAppRow()
                    MockupAIBadge()
                    MockupCaptureButton()
                }
                .padding(.bottom, 50)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden(true)
        .ignoresSafeArea()
        .onTapGesture(count: 2) { dismiss() }
    }
}

/// Draws L-shaped corner brackets for a viewfinder effect
private struct ViewfinderCorners: Shape {
    func path(in rect: CGRect) -> Path {
        let cornerLength: CGFloat = 30
        var path = Path()

        // Top-left
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + cornerLength))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + cornerLength, y: rect.minY))

        // Top-right
        path.move(to: CGPoint(x: rect.maxX - cornerLength, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + cornerLength))

        // Bottom-left
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY - cornerLength))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + cornerLength, y: rect.maxY))

        // Bottom-right
        path.move(to: CGPoint(x: rect.maxX - cornerLength, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - cornerLength))

        return path
    }
}

#Preview("A: Dashed") {
    CameraMockupView()
}

#Preview("B: Solid Card") {
    CameraMockupViewB()
}

#Preview("C: Viewfinder") {
    CameraMockupViewC()
}
