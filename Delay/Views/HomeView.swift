import SwiftUI

enum NewRuleType: String, Identifiable, CaseIterable {
    case timeLimit = "Time Limit"
    case scheduleBlock = "Scheduled Block"
    case blockingGroups = "Blocking Groups"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .timeLimit: return "hourglass"
        case .scheduleBlock: return "clock"
        case .blockingGroups: return "square.stack.3d.up"
        }
    }

    var subtitle: String {
        switch self {
        case .timeLimit: return "Set a daily time limit for apps"
        case .scheduleBlock: return "Block apps during specific hours"
        case .blockingGroups: return "Manage which apps to block"
        }
    }
}

struct HomeView: View {
    @Bindable var viewModel: HomeViewModel
    @Binding var showSettings: Bool
    @State private var headerAppeared = false
    @State private var carouselAppeared = false
    @State private var rulesAppeared = false
    @State private var buttonAppeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            // Scrollable content
            ScrollView {
                VStack(spacing: 0) {
                    // Custom header
                    header
                        .padding(.horizontal, DelayTheme.Spacing.lg)
                        .padding(.top, DelayTheme.Spacing.md)
                        .opacity(headerAppeared ? 1 : 0)
                        .offset(y: headerAppeared ? 0 : 12)

                    Spacer().frame(height: DelayTheme.Spacing.lg)

                    // Carousel
                    carousel
                        .frame(height: 440)
                        .opacity(carouselAppeared ? 1 : 0)
                        .offset(y: carouselAppeared ? 0 : 16)

                    // Page indicator
                    CarouselPageIndicator(currentPage: viewModel.currentPage, pageCount: 4)
                        .padding(.top, DelayTheme.Spacing.md)
                        .opacity(carouselAppeared ? 1 : 0)

                    // Rules section
                    rulesSection
                        .padding(.horizontal, DelayTheme.Spacing.lg)
                        .padding(.top, DelayTheme.Spacing.lg)
                        .opacity(rulesAppeared ? 1 : 0)
                        .offset(y: rulesAppeared ? 0 : 12)
                }
            }

            // Start Focus button pinned to bottom
            Button(action: { viewModel.startFocusFlow() }) {
                Text("Start Focus")
                    .delayPrimaryButton()
            }
            .padding(.horizontal, DelayTheme.Spacing.lg)
            .padding(.top, DelayTheme.Spacing.md)
            .padding(.bottom, DelayTheme.Spacing.lg)
            .opacity(buttonAppeared ? 1 : 0)
            .offset(y: buttonAppeared ? 0 : 12)
        }
        .delayGridBackground()
        .onAppear {
            guard !reduceMotion else {
                headerAppeared = true
                carouselAppeared = true
                rulesAppeared = true
                buttonAppeared = true
                return
            }
            withAnimation(.easeOut(duration: 0.5)) { headerAppeared = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) { carouselAppeared = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) { rulesAppeared = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.3)) { buttonAppeared = true }
        }
    }

    // MARK: - Rules Section

    private var rulesSection: some View {
        VStack(alignment: .leading, spacing: DelayTheme.Spacing.sm) {
            HStack {
                Text("Rules")
                    .font(.delayHeadline)
                    .foregroundStyle(DelayTheme.Colors.textPrimary)

                Spacer()

                Button(action: { viewModel.showNewRuleSheet = true }) {
                    Image(systemName: "plus")
                        .font(.delayHeadline)
                        .foregroundStyle(DelayTheme.Colors.primary)
                        .frame(width: 32, height: 32)
                }
            }

            if viewModel.goals.isEmpty {
                Text("No rules yet")
                    .font(.delayBody)
                    .foregroundStyle(DelayTheme.Colors.textTertiary)
                    .padding(.vertical, DelayTheme.Spacing.md)
            } else {
                VStack(spacing: 0) {
                    ForEach(viewModel.goals) { goal in
                        GoalRow(
                            goal: goal,
                            onToggle: { viewModel.toggleGoal(goal) },
                            onDelete: { viewModel.deleteGoal(goal) }
                        )

                        if goal.id != viewModel.goals.last?.id {
                            Divider()
                                .foregroundStyle(DelayTheme.Colors.border)
                        }
                    }
                }
            }
        }
        .padding(DelayTheme.Spacing.md)
        .background(DelayTheme.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
        .sheet(isPresented: $viewModel.showNewRuleSheet) {
            NewRuleMenuSheet()
                .presentationDetents([.height(320)])
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 2) {
            AppIconView(size: 36)

            Text("Delay")
                .font(.delayTitle)
                .foregroundStyle(.white)

            Spacer()

            Button(action: { showSettings = true }) {
                Image(systemName: "gearshape")
                    .font(.delayTitle3)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
        }
    }

    // MARK: - Carousel

    private var carousel: some View {
        TabView(selection: $viewModel.currentPage) {
            ScreenTimeCard(entry: viewModel.screenTime)
                .delayCard()
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.vertical, DelayTheme.Spacing.sm)
                .tag(0)

            StreakCalendarCard(completedDates: viewModel.completedDates)
                .delayCard()
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.vertical, DelayTheme.Spacing.sm)
                .tag(1)

            ScreenTimeSavedCard(minutesSaved: viewModel.minutesSavedToday)
                .delayCard()
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.vertical, DelayTheme.Spacing.sm)
                .tag(2)

            TasksCompleteCard(goals: viewModel.goals, completionHistory: viewModel.goalCompletionHistory)
                .delayCard()
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.vertical, DelayTheme.Spacing.sm)
                .tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

}

// MARK: - New Rule Menu Sheet

struct NewRuleMenuSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("New Rule")
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.top, DelayTheme.Spacing.lg)
                .padding(.bottom, DelayTheme.Spacing.md)

            VStack(spacing: 0) {
                ForEach(NewRuleType.allCases) { ruleType in
                    Button {
                        dismiss()
                        // TODO: Navigate to rule creation for ruleType
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: ruleType.icon)
                                .font(.delayHeadline)
                                .foregroundStyle(DelayTheme.Colors.primary)
                                .frame(width: 36, height: 36)
                                .background(DelayTheme.Colors.primary.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(ruleType.rawValue)
                                    .font(.delayHeadline)
                                    .foregroundStyle(DelayTheme.Colors.textPrimary)

                                Text(ruleType.subtitle)
                                    .font(.delayCaption)
                                    .foregroundStyle(DelayTheme.Colors.textSecondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.delayCaption)
                                .foregroundStyle(DelayTheme.Colors.textTertiary)
                        }
                        .padding(.horizontal, DelayTheme.Spacing.lg)
                        .padding(.vertical, 14)
                    }

                    if ruleType != NewRuleType.allCases.last {
                        Divider()
                            .padding(.leading, 66)
                    }
                }
            }

            Spacer()
        }
        .background(DelayTheme.Colors.background)
    }
}

#Preview {
    HomeView(viewModel: HomeViewModel(), showSettings: .constant(false))
}
