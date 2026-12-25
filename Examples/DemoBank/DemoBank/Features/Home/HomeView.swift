import SwiftUI

struct HomeView: View {
    let viewModel: HomeViewModel

    var body: some View {
        NavigationStack {
            List {
                if viewModel.hasFailed {
                    Label("The account could not be loaded", systemImage: "wifi.exclamationmark")
                }
                if let balance = viewModel.balance {
                    Section {
                        BalanceCard(balance: balance, card: viewModel.card)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                }
                Section("Operations") {
                    ForEach(viewModel.operations) { operation in
                        OperationRow(operation: operation)
                    }
                }
            }
            .navigationTitle("Demo Bank")
            .refreshable { await viewModel.load() }
            .task { await viewModel.load() }
        }
    }
}
