import SwiftUI

struct PickupBarChart: View {
    let data: [PickupData]

    private var totalPickups: Int {
        data.reduce(0) { $0 + $1.count }
    }

    // Group 24 hours into 12 two-hour blocks
    private var grouped: [(label: String, count: Int)] {
        stride(from: 0, to: 24, by: 2).map { startHour in
            let count = data.filter { $0.hour >= startHour && $0.hour < startHour + 2 }
                .reduce(0) { $0 + $1.count }
            let label = formatHour(startHour)
            return (label: label, count: count)
        }
    }

    private var maxCount: Int {
        grouped.map(\.count).max() ?? 1
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top label
            Text("PICKUPS")
                .font(.delayCardLabel)
                .foregroundStyle(DelayTheme.Colors.textSecondary)
                .tracking(1.4)
                .frame(maxWidth: .infinity)

            Spacer()

            // Content
            Text("\(totalPickups)")
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)

            Spacer().frame(height: 8)

            // Trend badge
            HStack(spacing: 6) {
                Image(systemName: "arrow.down.right")
                    .font(.delaySubheadline)
                    .fontWeight(.bold)
                Text("Below average")
                    .font(.delaySubheadline)
                    .fontWeight(.medium)
            }
            .foregroundStyle(DelayTheme.Colors.success)

            Spacer().frame(height: 20)

            HStack(alignment: .bottom, spacing: 4) {
                ForEach(Array(grouped.enumerated()), id: \.offset) { _, item in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(item.count == maxCount
                                ? DelayTheme.Colors.primary
                                : DelayTheme.Colors.accent)
                            .frame(
                                height: item.count > 0
                                    ? max(4, 140 * CGFloat(item.count) / CGFloat(maxCount))
                                    : 4
                            )

                        Text(item.label)
                            .font(.delayCaptionSmall)
                            .foregroundStyle(DelayTheme.Colors.textTertiary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func formatHour(_ hour: Int) -> String {
        switch hour {
        case 0: return "12a"
        case 2: return "2a"
        case 4: return "4a"
        case 6: return "6a"
        case 8: return "8a"
        case 10: return "10a"
        case 12: return "12p"
        case 14: return "2p"
        case 16: return "4p"
        case 18: return "6p"
        case 20: return "8p"
        case 22: return "10p"
        default: return ""
        }
    }
}

#Preview {
    PickupBarChart(data: MockDataService().pickupsToday())
        .delayCard()
        .padding()
}
