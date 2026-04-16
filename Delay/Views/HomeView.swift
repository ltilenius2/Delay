import SwiftUI
import FamilyControls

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
            Button(action: {
                HapticService.impact(.medium)
                viewModel.startFocusFlow()
            }) {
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
                        .foregroundStyle(DelayTheme.Colors.textPrimary)
                        .frame(width: 32, height: 32)
                }
            }

            if viewModel.rules.isEmpty {
                Text("No rules yet")
                    .font(.delayBody)
                    .foregroundStyle(DelayTheme.Colors.textTertiary)
                    .padding(.vertical, DelayTheme.Spacing.md)
            } else {
                VStack(spacing: 0) {
                    ForEach(viewModel.rules) { rule in
                        RuleRow(
                            rule: rule,
                            onToggle: { viewModel.toggleRule(rule) },
                            onDelete: { viewModel.deleteRule(rule) }
                        )

                        if rule.id != viewModel.rules.last?.id {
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
            RuleConfigSheet { rule, selection in
                viewModel.addRule(rule, selection: selection)
            }
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 2) {
            AppIconView(size: 36, inverted: true)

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

            TasksCompleteCard(focusesToday: viewModel.focusesToday, focusesThisWeek: viewModel.focusesThisWeek, dailyFocuses: viewModel.dailyFocusHistory)
                .delayCard()
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.vertical, DelayTheme.Spacing.sm)
                .tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .onChange(of: viewModel.currentPage) {
            HapticService.selection()
        }
    }

}

#Preview {
    HomeView(viewModel: HomeViewModel(), showSettings: .constant(false))
}
