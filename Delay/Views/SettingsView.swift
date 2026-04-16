import SwiftUI
import RevenueCatUI
import FamilyControls

struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()
    @State private var showPaywall = false
    @State private var showCustomerCenter = false
    @State private var showFocusAppPicker = false
    @State private var focusSelection = FamilyActivitySelection()
    private var subscription: SubscriptionService { .shared }
    private var screenTimeService: ScreenTimeService { .shared }

    var body: some View {
        List {
            // Subscription
            Section {
                if subscription.isProUser {
                    HStack {
                        Label("Delay Pro", systemImage: "checkmark.seal.fill")
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)
                        Spacer()
                        Text("Active")
                            .font(.delayFootnote)
                            .foregroundStyle(DelayTheme.Colors.textSecondary)
                    }

                    Button {
                        showCustomerCenter = true
                    } label: {
                        HStack {
                            Text("Manage Subscription")
                                .font(.delayBody)
                                .foregroundStyle(DelayTheme.Colors.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.delayCaption)
                                .foregroundStyle(DelayTheme.Colors.textTertiary)
                        }
                    }
                } else {
                    Button {
                        showPaywall = true
                    } label: {
                        HStack {
                            Label("Upgrade to Pro", systemImage: "star.fill")
                                .font(.delayBody)
                                .foregroundStyle(DelayTheme.Colors.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.delayCaption)
                                .foregroundStyle(DelayTheme.Colors.textTertiary)
                        }
                    }

                    Button {
                        Task { await SubscriptionService.shared.restorePurchases() }
                    } label: {
                        Text("Restore Purchases")
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)
                    }
                }
            } header: {
                Text("Subscription")
                    .font(.delaySubheadline)
                    .textCase(.uppercase)
            }

            // Notifications
            Section {
                Toggle("Push notifications", isOn: $viewModel.notificationsEnabled)
                    .font(.delayBody)
                    .onChange(of: viewModel.notificationsEnabled) { _, newValue in
                        HapticService.impact(.light)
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
                                .font(.delayFootnote)
                                .foregroundStyle(DelayTheme.Colors.primary)
                                .transition(.opacity)
                        }
                    }
                }
                .disabled(!viewModel.notificationsEnabled)
                .opacity(viewModel.notificationsEnabled ? 1 : 0.4)
            } header: {
                Text("Notifications")
                    .font(.delaySubheadline)
                    .textCase(.uppercase)
            } footer: {
                Text("Test sends a notification in 3 seconds. Minimize the app to see it.")
                    .font(.delayCaptionSmall)
            }

            // Screen Time
            Section {
                if screenTimeService.authorizationStatus == .approved {
                    HStack {
                        Label("Screen Time", systemImage: "hourglass")
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)
                        Spacer()
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("Active")
                                .font(.delayFootnote)
                                .foregroundStyle(DelayTheme.Colors.textSecondary)
                        }
                    }
                } else {
                    Button {
                        Task { await screenTimeService.requestAuthorization() }
                    } label: {
                        HStack {
                            Label("Grant Screen Time Access", systemImage: "hourglass")
                                .font(.delayBody)
                                .foregroundStyle(DelayTheme.Colors.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.delayCaption)
                                .foregroundStyle(DelayTheme.Colors.textTertiary)
                        }
                    }
                }
            } header: {
                Text("Screen Time")
                    .font(.delaySubheadline)
                    .textCase(.uppercase)
            } footer: {
                if screenTimeService.authorizationStatus != .approved {
                    Text("Screen Time access lets Delay block apps on your device when rules are active.")
                        .font(.delayCaptionSmall)
                }
            }

            // Focus
            Section {
                Button {
                    focusSelection = screenTimeService.loadFocusSelection() ?? FamilyActivitySelection()
                    showFocusAppPicker = true
                } label: {
                    HStack {
                        Label("Focus Apps", systemImage: "apps.iphone")
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)
                        Spacer()
                        if screenTimeService.hasFocusAppsSelected {
                            Text("Configured")
                                .font(.delayFootnote)
                                .foregroundStyle(DelayTheme.Colors.textSecondary)
                        }
                        Image(systemName: "chevron.right")
                            .font(.delayCaption)
                            .foregroundStyle(DelayTheme.Colors.textTertiary)
                    }
                }

                Picker("Block intensity", selection: $viewModel.blockIntensity) {
                    ForEach(SettingsViewModel.blockIntensityOptions, id: \.self) { option in
                        Text(option).tag(option)
                    }
                }
                .font(.delayBody)

                Toggle("Photo verification", isOn: $viewModel.photoVerification)
                    .font(.delayBody)
                    .onChange(of: viewModel.photoVerification) {
                        HapticService.impact(.light)
                    }
            } header: {
                Text("Focus")
                    .font(.delaySubheadline)
                    .textCase(.uppercase)
            } footer: {
                Text("Choose which apps get blocked when you start a focus session. Photo verification uses AI to confirm you've completed your goal.")
                    .font(.delayCaptionSmall)
            }

            // General
            Section {
                Toggle("Haptic feedback", isOn: $viewModel.hapticFeedback)
                    .font(.delayBody)
            } header: {
                Text("General")
                    .font(.delaySubheadline)
                    .textCase(.uppercase)
            }

            // Mockups
            Section {
                NavigationLink {
                    MockupsListView()
                } label: {
                    HStack {
                        Text("Screen Mockups")
                            .font(.delayBody)
                            .foregroundStyle(DelayTheme.Colors.textPrimary)
                        Spacer()
                        Image(systemName: "camera.viewfinder")
                            .foregroundStyle(DelayTheme.Colors.textSecondary)
                    }
                }
            } header: {
                Text("Developer")
                    .font(.delaySubheadline)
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
                    .font(.delaySubheadline)
                    .textCase(.uppercase)
            }

            // Footer
            Section {
                Text("Delay v1.0")
                    .font(.delayFootnote)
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
        .sheet(isPresented: $showPaywall) {
            if let offering = SubscriptionService.shared.proOffering {
                PaywallView(offering: offering)
                    .onPurchaseCompleted { _ in
                        showPaywall = false
                    }
                    .onRestoreCompleted { _ in
                        showPaywall = false
                    }
            } else {
                ProgressView()
            }
        }
        .sheet(isPresented: $showCustomerCenter) {
            CustomerCenterView()
        }
        .sheet(isPresented: $showFocusAppPicker) {
            FocusAppPickerSheet(selection: $focusSelection) {
                screenTimeService.saveFocusSelection(focusSelection)
            }
        }
    }
}

// MARK: - Focus App Picker Sheet

struct FocusAppPickerSheet: View {
    @Binding var selection: FamilyActivitySelection
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    private var selectionCount: Int {
        selection.applicationTokens.count + selection.categoryTokens.count
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if selectionCount > 0 {
                    Text("\(selectionCount) app\(selectionCount == 1 ? "" : "s") selected")
                        .font(.delayCaption)
                        .foregroundStyle(DelayTheme.Colors.primary)
                        .padding(.top, DelayTheme.Spacing.sm)
                }

                FamilyActivityPicker(selection: $selection)
            }
            .navigationTitle("Focus Apps")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(DelayTheme.Colors.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                    .font(.delayHeadline)
                    .foregroundStyle(DelayTheme.Colors.primary)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
