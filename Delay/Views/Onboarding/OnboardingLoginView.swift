import SwiftUI
import AuthenticationServices

struct OnboardingLoginView: View {
    @Bindable var viewModel: OnboardingViewModel
    @State private var contentVisible = false
    @State private var buttonsVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: DelayTheme.Spacing.xl) {
                VStack(spacing: DelayTheme.Spacing.md) {
                    AppIconView(size: 88)

                    Text(viewModel.isSignUp ? "Create your\naccount" : "Welcome\nback")
                        .font(.delayDisplay)
                        .foregroundStyle(DelayTheme.Colors.textPrimary)
                        .multilineTextAlignment(.center)

                    Text(viewModel.isSignUp ? "Sign up to sync your progress\nacross devices." : "Sign in to sync your progress\nacross devices.")
                        .font(.delayBody)
                        .foregroundStyle(DelayTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .opacity(contentVisible ? 1 : 0)
                .offset(y: contentVisible ? 0 : 15)

                VStack(spacing: DelayTheme.Spacing.sm) {
                    // Sign in with Apple
                    SignInWithAppleButton(viewModel.isSignUp ? .signUp : .signIn) { request in
                        let appleRequest = viewModel.prepareAppleSignIn()
                        request.requestedScopes = appleRequest.requestedScopes
                        request.nonce = appleRequest.nonce
                    } onCompletion: { result in
                        Task {
                            await viewModel.handleAppleSignIn(result: result)
                        }
                    }
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.medium))

                    // Email auth
                    if viewModel.showEmailFields {
                        emailFields
                    } else {
                        Button(action: { withAnimation { viewModel.showEmailFields = true } }) {
                            HStack(spacing: DelayTheme.Spacing.sm) {
                                Image(systemName: "envelope.fill")
                                    .font(.delayCallout)
                                Text(viewModel.isSignUp ? "Sign up with Email" : "Sign in with Email")
                            }
                            .delaySecondaryButton()
                        }
                    }

                    // Error display
                    if let error = viewModel.authError {
                        Text(error)
                            .font(.delayFootnote)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, DelayTheme.Spacing.lg)
                .opacity(buttonsVisible ? 1 : 0)
                .offset(y: buttonsVisible ? 0 : 10)
            }

            Spacer()

            // Loading indicator
            if viewModel.isAuthenticating {
                ProgressView()
                    .padding(.bottom, DelayTheme.Spacing.md)
            }

            VStack(spacing: DelayTheme.Spacing.xs) {
                Button(action: {
                    withAnimation { viewModel.isSignUp.toggle() }
                    viewModel.authError = nil
                }) {
                    Text(viewModel.isSignUp ? "Already have an account? **Sign in**" : "Don't have an account? **Sign up**")
                        .font(.delayFootnote)
                        .foregroundStyle(DelayTheme.Colors.textSecondary)
                }
                .disabled(viewModel.isAuthenticating)

                Button(action: { viewModel.skipAuth() }) {
                    Text("Skip for now")
                        .font(.delayFootnote)
                        .foregroundStyle(DelayTheme.Colors.textTertiary)
                }
                .disabled(viewModel.isAuthenticating)
            }
            .padding(.bottom, DelayTheme.Spacing.xl)
            .opacity(buttonsVisible ? 1 : 0)
        }
        .onAppear {
            if reduceMotion {
                contentVisible = true
                buttonsVisible = true
                return
            }
            withAnimation(.easeOut(duration: 0.6)) { contentVisible = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) { buttonsVisible = true }
        }
    }

    // MARK: - Email Fields

    private var emailFields: some View {
        VStack(spacing: DelayTheme.Spacing.sm) {
            TextField("Email", text: $viewModel.email)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .font(.delayBody)
                .padding(DelayTheme.Spacing.md)
                .background(DelayTheme.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))
                .overlay(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.small)
                        .stroke(DelayTheme.Colors.border, lineWidth: 1)
                )

            SecureField("Password", text: $viewModel.password)
                .textContentType(.password)
                .font(.delayBody)
                .padding(DelayTheme.Spacing.md)
                .background(DelayTheme.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))
                .overlay(
                    RoundedRectangle(cornerRadius: DelayTheme.Radius.small)
                        .stroke(DelayTheme.Colors.border, lineWidth: 1)
                )

            Button(action: {
                Task { await viewModel.signInWithEmail() }
            }) {
                Text(viewModel.isSignUp ? "Sign Up" : "Sign In")
                    .delayPrimaryButton()
            }
            .disabled(viewModel.isAuthenticating)
        }
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}
