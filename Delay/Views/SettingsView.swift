import SwiftUI

struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()

    var body: some View {
        List {
            // Notifications
            Section {
                Toggle("Push notifications", isOn: $viewModel.notificationsEnabled)
                    .font(.delayBody)
                    .onChange(of: viewModel.notificationsEnabled) { _, newValue in
                        viewModel.toggleNotifications(newValue)
                    }

                Button {
                    viewModel.sendTestNotification()
                } label: {
                    HStack {
                        Text("Test notification")
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)
                        Spacer()
                        if viewModel.testNotificationSent {
                            Text("Sent!")
                                .font(.delayCaption)
                                .foregroundStyle(DelayTheme.Colors.primary)
                                .transition(.opacity)
                        }
                    }
                }
                .disabled(!viewModel.notificationsEnabled)
                .opacity(viewModel.notificationsEnabled ? 1 : 0.4)
            } header: {
                Text("Notifications")
                    .font(.delayCaption)
                    .textCase(.uppercase)
            } footer: {
                Text("Test sends a notification in 3 seconds. Minimize the app to see it.")
                    .font(.delayCaptionSmall)
            }

            // Blocking
            Section {
                Picker("Block intensity", selection: $viewModel.blockIntensity) {
                    ForEach(SettingsViewModel.blockIntensityOptions, id: \.self) { option in
                        Text(option).tag(option)
                    }
                }
                .font(.delayBody)

                Toggle("Photo verification", isOn: $viewModel.photoVerification)
                    .font(.delayBody)
            } header: {
                Text("Blocking")
                    .font(.delayCaption)
                    .textCase(.uppercase)
            } footer: {
                Text("Photo verification uses AI to confirm you've completed your goal before unlocking.")
                    .font(.delayCaptionSmall)
            }

            // General
            Section {
                Toggle("Haptic feedback", isOn: $viewModel.hapticFeedback)
                    .font(.delayBody)
            } header: {
                Text("General")
                    .font(.delayCaption)
                    .textCase(.uppercase)
            }

            // About
            Section {
                HStack {
                    Text("Version")
                        .font(.delayBody)
                    Spacer()
                    Text("1.0")
                        .font(.delayBody)
                        .foregroundStyle(DelayTheme.Colors.textSecondary)
                }

                Button(action: {}) {
                    Text("Terms of Service")
                        .font(.delayBody)
                        .foregroundStyle(DelayTheme.Colors.textPrimary)
                }

                Button(action: {}) {
                    Text("Privacy Policy")
                        .font(.delayBody)
                        .foregroundStyle(DelayTheme.Colors.textPrimary)
                }
            } header: {
                Text("About")
                    .font(.delayCaption)
                    .textCase(.uppercase)
            }

            // Footer
            Section {
                Text("Delay v1.0")
                    .font(.delayCaption)
                    .foregroundStyle(DelayTheme.Colors.textTertiary)
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.insetGrouped)
        .tint(DelayTheme.Colors.primary)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            viewModel.onAppear()
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
