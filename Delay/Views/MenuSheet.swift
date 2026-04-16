import SwiftUI

struct MenuSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let menuItems: [(icon: String, title: String)] = [
        ("person.fill", "Profile"),
        ("chart.bar.fill", "Statistics"),
        ("questionmark.circle.fill", "Help & Support"),
        ("info.circle.fill", "About"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Handle
            Capsule()
                .fill(DelayTheme.Colors.textTertiary.opacity(0.4))
                .frame(width: 36, height: 4)
                .frame(maxWidth: .infinity)
                .padding(.top, 12)

            // Title
            Text("Menu")
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.top, DelayTheme.Spacing.lg)
                .padding(.bottom, DelayTheme.Spacing.md)

            // Menu items
            ForEach(menuItems, id: \.title) { item in
                Button(action: { dismiss() }) {
                    HStack(spacing: 16) {
                        Image(systemName: item.icon)
                            .font(.delayTitle3)
                            .foregroundStyle(DelayTheme.Colors.textSecondary)
                            .frame(width: 28)

                        Text(item.title)
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.delaySubheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(DelayTheme.Colors.textTertiary)
                    }
                    .padding(.horizontal, DelayTheme.Spacing.lg)
                    .padding(.vertical, 16)
                }

                if item.title != menuItems.last?.title {
                    Divider()
                        .padding(.leading, 68)
                }
            }

            Spacer()
        }
    }
}

#Preview {
    MenuSheet()
        .presentationDetents([.medium])
}
