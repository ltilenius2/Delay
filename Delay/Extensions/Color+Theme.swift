import SwiftUI

// MARK: - Delay Design System

enum DelayTheme {

    // MARK: Colors

    enum Colors {
        // Primary — muted sage green
        static let primary = Color(hex: "4d694e")
        static let primaryForeground = Color(hex: "ffffff")
        static let primaryInverse = Color(hex: "ffffff")

        // Secondary — warm neutral
        static let secondary = Color(hex: "e8e8e6")
        static let secondaryForeground = Color(hex: "2d2d2d")

        // Accent — light sage
        static let accent = Color(hex: "e4ece4")
        static let accentForeground = Color(hex: "4d694e")

        // Backgrounds
        static let background = Color(hex: "fafaf9")
        static let card = Color(hex: "ffffff")
        static let cardForeground = Color(hex: "2d2d2d")
        static let surface = Color(hex: "ffffff")

        // Text
        static let foreground = Color(hex: "2d2d2d")
        static let textPrimary = Color(hex: "2d2d2d")
        static let textSecondary = Color(hex: "888888")
        static let textTertiary = Color(hex: "b0b0ae")

        // Muted
        static let muted = Color(hex: "e8e8e6")
        static let mutedForeground = Color(hex: "888888")

        // Overlay
        static let overlay = Color(hex: "2d2d2d").opacity(0.92)

        // Semantic
        static let success = Color(hex: "4d694e")
        static let error = Color(hex: "ef4444")
        static let destructive = Color(hex: "ef4444")

        // Border & Input
        static let border = Color(hex: "d0d0ce")
        static let input = Color(hex: "d0d0ce")
        static let ring = Color(hex: "4d694e")
    }

    // MARK: Spacing

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: Radius

    enum Radius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let pill: CGFloat = 999
    }
}

// MARK: - Hex Color Initializer

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
