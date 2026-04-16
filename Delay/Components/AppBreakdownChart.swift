import SwiftUI

struct AppBreakdownChart: View {
    let apps: [AppUsage]

    private var maxMinutes: Int {
        apps.map(\.minutes).max() ?? 1
    }

    private var totalMinutes: Int {
        apps.reduce(0) { $0 + $1.minutes }
    }

    private var totalFormatted: String {
        let hours = totalMinutes / 60
        let mins = totalMinutes % 60
        return hours > 0 ? "\(hours)h \(mins)m" : "\(mins)m"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top label
            Text("MOST USED")
                .font(.delayCardLabel)
                .foregroundStyle(DelayTheme.Colors.textSecondary)
                .tracking(1.4)
                .frame(maxWidth: .infinity)

            Spacer()

            // Content
            Text(totalFormatted)
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)
                .monospacedDigit()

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

            VStack(spacing: 12) {
                ForEach(apps) { app in
                    HStack(spacing: 10) {
                        Image(systemName: app.iconName)
                            .font(.delaySubheadline)
                            .foregroundStyle(app.color)
                            .frame(width: 20)

                        Text(app.appName)
                            .font(.delayCaptionSmall)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)
                            .frame(width: 66, alignment: .leading)

                        GeometryReader { geo in
                            RoundedRectangle(cornerRadius: 3)
                                .fill(app.color)
                                .frame(
                                    width: geo.size.width * CGFloat(app.minutes) / CGFloat(maxMinutes)
                                )
                                .frame(maxHeight: .infinity)
                        }
                        .frame(height: 14)

                        Text("\(app.minutes)m")
                            .font(.delayCaptionSmall)
                            .foregroundStyle(DelayTheme.Colors.textSecondary)
                            .monospacedDigit()
                            .frame(width: 30, alignment: .trailing)
                    }
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    AppBreakdownChart(apps: MockDataService().topApps())
        .delayCard()
        .padding()
}
