import SwiftUI

struct GoalEntryView: View {
    @Bindable var viewModel: HomeViewModel
    @FocusState private var isFocused: Bool
    @State private var contentAppeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var canContinue: Bool {
        !viewModel.dailyGoal.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        ZStack {
            DelayTheme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Close button
                HStack {
                    Button(action: { viewModel.cancelFocusFlow() }) {
                        Image(systemName: "xmark")
                            .font(.delayHeadline)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)
                            .frame(width: 44, height: 44)
                    }
                    Spacer()
                }
                .padding(.horizontal, DelayTheme.Spacing.md)

                Spacer()

                // Content
                VStack(spacing: DelayTheme.Spacing.xl) {
                    Text("What's your\nfocus today?")
                        .font(.delayDisplay)
                        .foregroundStyle(DelayTheme.Colors.textPrimary)
                        .multilineTextAlignment(.center)

                    TextField("e.g. Finish my essay", text: $viewModel.dailyGoal)
                        .font(.delayBody)
                        .foregroundStyle(DelayTheme.Colors.textPrimary)
                        .multilineTextAlignment(.center)
                        .focused($isFocused)
                        .padding(DelayTheme.Spacing.md)
                        .background(DelayTheme.Colors.card)
                        .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))
                        .overlay(
                            RoundedRectangle(cornerRadius: DelayTheme.Radius.small)
                                .stroke(
                                    isFocused ? DelayTheme.Colors.primary : DelayTheme.Colors.border,
                                    lineWidth: 1
                                )
                        )
                        .padding(.horizontal, DelayTheme.Spacing.xl)
                }
                .opacity(contentAppeared ? 1 : 0)
                .offset(y: contentAppeared ? 0 : 16)

                Spacer()

                // Continue button
                Button(action: { viewModel.submitGoal() }) {
                    Text("Continue")
                        .delayPrimaryButton()
                }
                .disabled(!canContinue)
                .opacity(canContinue ? 1 : 0.4)
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .padding(.bottom, DelayTheme.Spacing.lg)
            }
        }
        .onAppear {
            isFocused = true
            guard !reduceMotion else {
                contentAppeared = true
                return
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.15)) {
                contentAppeared = true
            }
        }
    }
}

#Preview {
    GoalEntryView(viewModel: HomeViewModel())
}
