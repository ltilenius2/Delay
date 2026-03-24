import SwiftUI

struct ContentView: View {
    @State private var showSettings = false
    @State private var viewModel = HomeViewModel()

    var body: some View {
        HomeView(viewModel: viewModel, showSettings: $showSettings)
            .sheet(isPresented: $showSettings) {
                NavigationStack {
                    SettingsView()
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Done") { showSettings = false }
                                    .font(.delayHeadline)
                                    .foregroundStyle(DelayTheme.Colors.textPrimary)
                            }
                        }
                }
            }
    }
}

#Preview {
    ContentView()
}
