import SwiftUI

struct RuleRow: View {
    let rule: Rule
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Category icon
            Image(systemName: rule.category.icon)
                .font(.system(size: 14))
                .foregroundStyle(rule.isEnabled ? rule.category.color : DelayTheme.Colors.textTertiary)
                .frame(width: 28, height: 28)
                .background(
                    (rule.isEnabled ? rule.category.color : DelayTheme.Colors.textTertiary).opacity(0.12)
                )
                .clipShape(RoundedRectangle(cornerRadius: 6))

            // Name
            VStack(alignment: .leading, spacing: 1) {
                Text(rule.name)
                    .font(.delayBody)
                    .foregroundStyle(rule.isEnabled ? DelayTheme.Colors.textPrimary : DelayTheme.Colors.textTertiary)
                    .lineLimit(1)

                Text("\(rule.formattedTime) · \(rule.intensity.rawValue)")
                    .font(.delayCaptionSmall)
                    .foregroundStyle(DelayTheme.Colors.textSecondary)
            }

            Spacer()

            // Category label
            Text(rule.category.rawValue)
                .font(.delayCaptionSmall)
                .foregroundStyle(DelayTheme.Colors.textTertiary)
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .onTapGesture(perform: onToggle)
        .swipeActions(edge: .trailing) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

#Preview {
    List {
        RuleRow(
            rule: Rule(name: "No late-night scrolling", category: .social, minuteLimit: 30, intensity: .delay5s),
            onToggle: {},
            onDelete: {}
        )
        RuleRow(
            rule: Rule(name: "Gaming limit", category: .games, minuteLimit: 60, intensity: .fullBlock),
            onToggle: {},
            onDelete: {}
        )
        RuleRow(
            rule: Rule(name: "News diet", category: .news, minuteLimit: 15, intensity: .nudge, isEnabled: false),
            onToggle: {},
            onDelete: {}
        )
    }
    .listStyle(.plain)
}
