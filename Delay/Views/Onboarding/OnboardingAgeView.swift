import SwiftUI

struct OnboardingAgeView: View {
    @Bindable var viewModel: OnboardingViewModel
    @State private var titleVisible = false
    @State private var pickerVisible = false
    @State private var buttonVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: DelayTheme.Spacing.xl) {
                Text("How old\nare you?")
                    .font(.delayDisplay)
                    .foregroundStyle(DelayTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .opacity(titleVisible ? 1 : 0)
                    .offset(y: titleVisible ? 0 : 20)

                Picker("Age", selection: $viewModel.userAge) {
                    ForEach(OnboardingViewModel.ageRange, id: \.self) { age in
                        Text("\(age)")
                            .tag(age)
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: 150)
                .opacity(pickerVisible ? 1 : 0)
                .offset(y: pickerVisible ? 0 : 15)
            }

            Spacer()

            Button(action: { viewModel.advance() }) {
                Text("Continue")
                    .delayPrimaryButton()
            }
            .padding(.horizontal, DelayTheme.Spacing.lg)
            .padding(.bottom, DelayTheme.Spacing.xl)
            .opacity(buttonVisible ? 1 : 0)
            .offset(y: buttonVisible ? 0 : 10)
        }
        .onAppear {
            if reduceMotion {
                titleVisible = true
                pickerVisible = true
                buttonVisible = true
                return
            }
            withAnimation(.easeOut(duration: 0.6)) { titleVisible = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.15)) { pickerVisible = true }
            withAnimation(.easeOut(duration: 0.4).delay(0.3)) { buttonVisible = true }
        }
    }
}
