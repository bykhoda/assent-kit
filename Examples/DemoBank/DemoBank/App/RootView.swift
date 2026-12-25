import SwiftUI

struct RootView: View {
    @Bindable var coordinator: AppCoordinator

    var body: some View {
        TabView(selection: $coordinator.tab) {
            Tab("Account", systemImage: "creditcard", value: AppCoordinator.Tab.home) {
                HomeView(viewModel: coordinator.home)
            }
            Tab("Assistant", systemImage: "sparkles", value: AppCoordinator.Tab.assistant) {
                if let assistant = coordinator.assistant {
                    AssistantView(viewModel: assistant)
                }
            }
            Tab("Journal", systemImage: "list.bullet.clipboard", value: AppCoordinator.Tab.journal) {
                JournalView(viewModel: coordinator.journal)
            }
        }
        .sheet(item: $coordinator.settings) { settings in
            SettingsView(viewModel: settings)
        }
    }
}
