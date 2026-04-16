import SwiftUI
import FamilyControls

struct RuleConfigSheet: View {
    let onAdd: (Rule, FamilyActivitySelection) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var ruleName: String = ""
    @State private var minuteLimit: Int = 30
    @State private var selectedIntensity: BlockIntensity = .nudge
    @State private var activitySelection = FamilyActivitySelection()
    @FocusState private var nameFieldFocused: Bool

    private var screenTimeService: ScreenTimeService { .shared }

    private var hasAppsSelected: Bool {
        !activitySelection.applicationTokens.isEmpty ||
        !activitySelection.categoryTokens.isEmpty ||
        !activitySelection.webDomainTokens.isEmpty
    }

    private var canCreate: Bool {
        !ruleName.trimmingCharacters(in: .whitespaces).isEmpty && hasAppsSelected
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DelayTheme.Spacing.lg) {
                    // 1. Rule name
                    nameSection

                    // 2. Choose apps to block
                    appPickerSection

                    // 3. Time limit
                    timeLimitSection

                    // 4. Block intensity
                    intensitySection
                }
                .padding(DelayTheme.Spacing.lg)
            }
            .navigationTitle("New Rule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(DelayTheme.Colors.textSecondary)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: {
                    let rule = Rule(
                        name: ruleName.trimmingCharacters(in: .whitespaces),
                        category: .other,
                        minuteLimit: minuteLimit,
                        intensity: selectedIntensity
                    )
                    onAdd(rule, activitySelection)
                    dismiss()
                }) {
                    Text("Create Rule")
                        .delayPrimaryButton()
                }
                .disabled(!canCreate)
                .opacity(canCreate ? 1 : 0.4)
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.bottom, DelayTheme.Spacing.md)
                .background(.ultraThinMaterial)
            }
        }
    }

    // MARK: - Name

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: DelayTheme.Spacing.sm) {
            Text("Rule name")
                .font(.delayHeadline)
                .foregroundStyle(DelayTheme.Colors.textPrimary)

            TextField("e.g. No late-night scrolling", text: $ruleName)
                .font(.delayBody)
                .padding(14)
                .background(DelayTheme.Colors.secondary)
                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))
                .overlay(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.small)
                        .stroke(nameFieldFocused ? DelayTheme.Colors.primary : Color.clear, lineWidth: 1.5)
                )
                .focused($nameFieldFocused)
        }
    }

    // MARK: - App Picker

    private var appPickerSection: some View {
        VStack(alignment: .leading, spacing: DelayTheme.Spacing.sm) {
            Text("Choose apps")
                .font(.delayHeadline)
                .foregroundStyle(DelayTheme.Colors.textPrimary)

            if screenTimeService.authorizationStatus == .approved {
                FamilyActivityPicker(selection: $activitySelection)
                    .frame(height: 300)
                    .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))

                if hasAppsSelected {
                    let count = activitySelection.applicationTokens.count + activitySelection.categoryTokens.count
                    Text("\(count) app\(count == 1 ? "" : "s")/categor\(activitySelection.categoryTokens.count == 1 ? "y" : "ies") selected")
                        .font(.delayCaption)
                        .foregroundStyle(DelayTheme.Colors.primary)
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "hourglass")
                        .font(.system(size: 28))
                        .foregroundStyle(DelayTheme.Colors.textTertiary)

                    Text("Screen Time access required")
                        .font(.delayBody)
                        .foregroundStyle(DelayTheme.Colors.textSecondary)

                    Button {
                        Task { await screenTimeService.requestAuthorization() }
                    } label: {
                        Text("Grant Access")
                            .font(.delayHeadline)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 10)
                            .background(DelayTheme.Colors.primary)
                            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, DelayTheme.Spacing.xl)
                .background(DelayTheme.Colors.secondary)
                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
            }
        }
    }

    // MARK: - Time Limit

    private var timeLimitSection: some View {
        VStack(alignment: .leading, spacing: DelayTheme.Spacing.sm) {
            HStack {
                Text("Time limit")
                    .font(.delayHeadline)
                    .foregroundStyle(DelayTheme.Colors.textPrimary)

                Spacer()

                Text(formattedMinuteLimit)
                    .font(.delayHeadline)
                    .foregroundStyle(DelayTheme.Colors.primary)
                    .monospacedDigit()
            }

            HStack(spacing: 14) {
                Button {
                    HapticService.impact(.light)
                    if minuteLimit > 5 { minuteLimit -= 5 }
                } label: {
                    Image(systemName: "minus")
                        .font(.delayHeadline)
                        .foregroundStyle(minuteLimit > 5 ? DelayTheme.Colors.textPrimary : DelayTheme.Colors.textTertiary)
                        .frame(width: 44, height: 44)
                        .background(DelayTheme.Colors.secondary)
                        .clipShape(Circle())
                }
                .disabled(minuteLimit <= 5)

                GeometryReader { geo in
                    let steps = 24 // 5 to 120 in steps of 5
                    let stepWidth = geo.size.width / CGFloat(steps)
                    let currentStep = (minuteLimit - 5) / 5

                    ZStack(alignment: .leading) {
                        // Track
                        RoundedRectangle(cornerRadius: 3)
                            .fill(DelayTheme.Colors.secondary)
                            .frame(height: 6)

                        // Fill
                        RoundedRectangle(cornerRadius: 3)
                            .fill(DelayTheme.Colors.primary)
                            .frame(width: CGFloat(currentStep) * stepWidth, height: 6)

                        // Thumb
                        Circle()
                            .fill(DelayTheme.Colors.primary)
                            .frame(width: 24, height: 24)
                            .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                            .offset(x: CGFloat(currentStep) * stepWidth - 12)
                    }
                    .frame(height: 24)
                    .frame(maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                let fraction = max(0, min(1, value.location.x / geo.size.width))
                                let step = Int(round(fraction * CGFloat(steps)))
                                minuteLimit = max(5, min(120, (step * 5) + 5))
                            }
                    )
                }
                .frame(height: 44)

                Button {
                    HapticService.impact(.light)
                    if minuteLimit < 120 { minuteLimit += 5 }
                } label: {
                    Image(systemName: "plus")
                        .font(.delayHeadline)
                        .foregroundStyle(minuteLimit < 120 ? DelayTheme.Colors.textPrimary : DelayTheme.Colors.textTertiary)
                        .frame(width: 44, height: 44)
                        .background(DelayTheme.Colors.secondary)
                        .clipShape(Circle())
                }
                .disabled(minuteLimit >= 120)
            }
        }
    }

    private var formattedMinuteLimit: String {
        if minuteLimit >= 60 {
            let hrs = minuteLimit / 60
            let mins = minuteLimit % 60
            if mins == 0 { return "\(hrs)h 0m" }
            return "\(hrs)h \(mins)m"
        }
        return "\(minuteLimit) min"
    }

    // MARK: - Intensity

    private var intensitySection: some View {
        VStack(alignment: .leading, spacing: DelayTheme.Spacing.sm) {
            Text("Block intensity")
                .font(.delayHeadline)
                .foregroundStyle(DelayTheme.Colors.textPrimary)

            VStack(spacing: 0) {
                ForEach(BlockIntensity.allCases) { intensity in
                    Button {
                        HapticService.selection()
                        selectedIntensity = intensity
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: intensity.icon)
                                .font(.delayBody)
                                .foregroundStyle(
                                    selectedIntensity == intensity
                                        ? DelayTheme.Colors.primary
                                        : DelayTheme.Colors.textTertiary
                                )
                                .frame(width: 28)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(intensity.rawValue)
                                    .font(.delayBody)
                                    .foregroundStyle(DelayTheme.Colors.textPrimary)

                                Text(intensity.subtitle)
                                    .font(.delayCaptionSmall)
                                    .foregroundStyle(DelayTheme.Colors.textSecondary)
                            }

                            Spacer()

                            Image(systemName: selectedIntensity == intensity ? "checkmark.circle.fill" : "circle")
                                .font(.delayTitle3)
                                .foregroundStyle(
                                    selectedIntensity == intensity
                                        ? DelayTheme.Colors.primary
                                        : DelayTheme.Colors.textTertiary
                                )
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, DelayTheme.Spacing.md)
                    }

                    if intensity != BlockIntensity.allCases.last {
                        Divider()
                            .padding(.leading, 56)
                    }
                }
            }
            .background(DelayTheme.Colors.secondary)
            .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
        }
    }
}

#Preview {
    RuleConfigSheet { _, _ in }
}
