import SwiftUI

struct HomeView: View {
    @Bindable var viewModel: HomeViewModel
    @Binding var showSettings: Bool
    @FocusState private var goalFieldFocused: Bool
    @State private var headerAppeared = false
    @State private var carouselAppeared = false
    @State private var goalAppeared = false
    @State private var buttonAppeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            DelayTheme.Colors.background
                .ignoresSafeArea()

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

                        // Daily goal
                        dailyGoalField
                            .padding(.horizontal, DelayTheme.Spacing.lg)
                            .padding(.top, DelayTheme.Spacing.lg)
                            .opacity(goalAppeared ? 1 : 0)
                            .offset(y: goalAppeared ? 0 : 12)
                    }
                }

                // Action button pinned to bottom
                Button(action: {
                    if viewModel.blockState == .unblocked {
                        viewModel.toggleBlock()
                    } else if viewModel.blockState == .blocked {
                        viewModel.beginUnlock()
                    }
                }) {
                    Text(viewModel.actionButtonTitle)
                        .delayPrimaryButton()
                }
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.top, DelayTheme.Spacing.md)
                .padding(.bottom, DelayTheme.Spacing.lg)
                .opacity(buttonAppeared ? 1 : 0)
                .offset(y: buttonAppeared ? 0 : 12)
            }

            // MARK: - Toast Overlays

            // Blocked toast
            if viewModel.showBlockedToast {
                toastOverlay {
                    VStack(spacing: 20) {
                        Image("strategy")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(height: 200)

                        VStack(spacing: 6) {
                            Text("You're now focused")
                                .font(.delayTitle)
                                .foregroundStyle(DelayTheme.Colors.textPrimary)

                            Text("Complete your goal to unlock")
                                .font(.delayBody)
                                .foregroundStyle(DelayTheme.Colors.textPrimary.opacity(0.7))
                        }
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }

            // Daily streak popup
            if viewModel.showStreakPopup {
                streakToastOverlay {
                    VStack(spacing: 0) {
                        // Trophy illustration
                        Image("trophy")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(height: 120)
                            .scaleEffect(viewModel.flameAppeared ? 1.0 : 0.3)
                            .opacity(viewModel.flameAppeared ? 1 : 0)
                            .phaseAnimator(
                                [false, true],
                                trigger: viewModel.streakSubtitleVisible
                            ) { content, phase in
                                content
                                    .scaleEffect(phase ? 1.04 : 1.0)
                            } animation: { _ in
                                .easeInOut(duration: 2.0)
                            }

                        Spacer().frame(height: DelayTheme.Spacing.md)

                        // Streak counter — reads as one unit
                        VStack(spacing: 2) {
                            Text("\(viewModel.displayedStreak)")
                                .font(.system(size: 72, weight: .bold, design: .serif))
                                .foregroundStyle(DelayTheme.Colors.textPrimary)
                                .contentTransition(.numericText(value: Double(viewModel.displayedStreak)))
                                .animation(.spring(response: 0.6, dampingFraction: 0.72), value: viewModel.displayedStreak)

                            Text("DAY STREAK")
                                .font(.delayCaption)
                                .tracking(1.4)
                                .foregroundStyle(DelayTheme.Colors.textPrimary)
                                .opacity(viewModel.streakLabelVisible ? 1 : 0)
                                .offset(y: viewModel.streakLabelVisible ? 0 : 8)
                        }

                        Spacer().frame(height: DelayTheme.Spacing.lg)

                        // Subtitle with upward reveal
                        Text("Keep it going!")
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textPrimary.opacity(0.5))
                            .opacity(viewModel.streakSubtitleVisible ? 1 : 0)
                            .offset(y: viewModel.streakSubtitleVisible ? 0 : 6)
                    }
                }
                .transition(
                    .asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.92)),
                        removal: .opacity
                    )
                )
            }
        }
        .animation(.easeInOut(duration: 0.35), value: viewModel.showBlockedToast)
        .animation(.easeInOut(duration: 0.35), value: viewModel.showStreakPopup)
        .animation(.easeInOut(duration: 0.3), value: viewModel.blockState)
        .onAppear {
            guard !reduceMotion else {
                headerAppeared = true
                carouselAppeared = true
                goalAppeared = true
                buttonAppeared = true
                return
            }
            withAnimation(.easeOut(duration: 0.5)) { headerAppeared = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) { carouselAppeared = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) { goalAppeared = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.3)) { buttonAppeared = true }
        }
        .fullScreenCover(isPresented: Binding(
            get: { viewModel.showCamera },
            set: { if !$0 { viewModel.cancelUnlock() } }
        )) {
            CameraOverlay(
                onCapture: { viewModel.handlePhotoCapture() },
                onCancel: { viewModel.cancelUnlock() }
            )
        }
    }

    // MARK: - Toast Containers

    private func toastOverlay<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            content()
                .padding(DelayTheme.Spacing.xl)
        }
    }

    private func streakToastOverlay<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            content()
                .padding(.horizontal, DelayTheme.Spacing.xl)
                .padding(.vertical, DelayTheme.Spacing.xxl)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Delay")
                .font(.delayTitle)
                .foregroundStyle(DelayTheme.Colors.textPrimary)

            Spacer()

            Button(action: { showSettings = true }) {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(DelayTheme.Colors.textPrimary)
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

            PickupBarChart(data: viewModel.pickups)
                .delayCard()
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.vertical, DelayTheme.Spacing.sm)
                .tag(2)

            AppBreakdownChart(apps: viewModel.topApps)
                .delayCard()
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.vertical, DelayTheme.Spacing.sm)
                .tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    // MARK: - Daily Goal

    private var dailyGoalField: some View {
        VStack(alignment: .leading, spacing: DelayTheme.Spacing.sm) {
            Text("Daily goal")
                .font(.delayCaption)
                .foregroundStyle(DelayTheme.Colors.textTertiary)
                .textCase(.uppercase)
                .tracking(1.2)
                .frame(maxWidth: .infinity)

            TextField("What's your goal today?", text: $viewModel.dailyGoal)
                .font(.delayBody)
                .foregroundStyle(DelayTheme.Colors.textPrimary)
                .focused($goalFieldFocused)
                .padding(DelayTheme.Spacing.md)
                .background(DelayTheme.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))
                .overlay(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.small)
                        .stroke(
                            goalFieldFocused ? DelayTheme.Colors.primary : DelayTheme.Colors.border,
                            lineWidth: 1
                        )
                )
        }
    }
}

#Preview {
    HomeView(viewModel: HomeViewModel(), showSettings: .constant(false))
}
