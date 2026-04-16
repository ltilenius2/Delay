import SwiftUI

enum MockupScreen: String, Identifiable, CaseIterable {
    case verificationA = "verificationA"
    case verificationB = "verificationB"
    case verificationC = "verificationC"
    case lockScreen = "lockScreen"
    case successReceipt = "successReceipt"

    var id: String { rawValue }
}

struct MockupsListView: View {
    @State private var selectedMockup: MockupScreen?

    var body: some View {
        List {
            Section {
                Button { selectedMockup = .verificationA } label: {
                    MockupRow(
                        icon: "camera.fill",
                        title: "Verification — Dashed",
                        subtitle: "Dashed border photo placeholder with illustration"
                    )
                }

                Button { selectedMockup = .verificationB } label: {
                    MockupRow(
                        icon: "camera.fill",
                        title: "Verification — Card",
                        subtitle: "Solid sage card with illustration and camera prompt"
                    )
                }

                Button { selectedMockup = .verificationC } label: {
                    MockupRow(
                        icon: "camera.viewfinder",
                        title: "Verification — Viewfinder",
                        subtitle: "Corner brackets with camera viewfinder style"
                    )
                }
            } header: {
                Text("Camera Variants")
                    .font(.delaySubheadline)
                    .textCase(.uppercase)
            }

            Section {
                Button { selectedMockup = .lockScreen } label: {
                    MockupRow(
                        icon: "lock.fill",
                        title: "The Lock Screen",
                        subtitle: "Sage overlay, timer, blocked app grid"
                    )
                }

                Button { selectedMockup = .successReceipt } label: {
                    MockupRow(
                        icon: "checkmark.seal.fill",
                        title: "The Success Receipt",
                        subtitle: "Photo proof card, trophy, apps unlocked"
                    )
                }
            } header: {
                Text("Flow Screens")
                    .font(.delaySubheadline)
                    .textCase(.uppercase)
            } footer: {
                Text("Tap a mockup to view full-screen. Double-tap to dismiss.")
                    .font(.delayCaptionSmall)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Mockups")
        .navigationBarTitleDisplayMode(.large)
        .fullScreenCover(item: $selectedMockup) { mockup in
            switch mockup {
            case .verificationA:
                CameraMockupView()
            case .verificationB:
                CameraMockupViewB()
            case .verificationC:
                CameraMockupViewC()
            case .lockScreen:
                CameraMockupView2()
            case .successReceipt:
                CameraMockupView3()
            }
        }
    }
}

// MARK: - Row

private struct MockupRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: DelayTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.delayBody)
                .foregroundStyle(DelayTheme.Colors.primary)
                .frame(width: 32, height: 32)
                .background(DelayTheme.Colors.accent)
                .clipShape(RoundedRectangle(cornerRadius: DelayTheme.Radius.small))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.delayBody)
                    .foregroundStyle(DelayTheme.Colors.textPrimary)
                Text(subtitle)
                    .font(.delayCaptionSmall)
                    .foregroundStyle(DelayTheme.Colors.textSecondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        MockupsListView()
    }
}
