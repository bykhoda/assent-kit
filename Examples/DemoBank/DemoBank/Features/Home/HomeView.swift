import SwiftUI

struct HomeView: View {
    @Bindable var viewModel: HomeViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                topBar
                BalanceHeader(balance: viewModel.balance, card: viewModel.card)
                    .padding(.top, 40)
                actions.padding(.top, 32)
                OperationList(operations: viewModel.operations)
                    .padding(.top, 36)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .screen()
        .refreshable { await viewModel.load() }
        .task { await viewModel.load() }
        .alert("Something went wrong", isPresented: isShowingError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(verbatim: viewModel.errorMessage ?? "")
        }
    }

    private var topBar: some View {
        HStack {
            BrandMark()
            Spacer()
            Button("Settings", systemImage: "slider.horizontal.3", action: viewModel.openSettings)
                .labelStyle(.iconOnly)
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
        }
        .padding(.horizontal, 4)
        .padding(.top, 8)
    }

    private var actions: some View {
        HStack(alignment: .top, spacing: 20) {
            CircleAction(title: "Transfer", systemImage: "arrow.up", isProminent: true, action: viewModel.startTransfer)
            CircleAction(title: "Ask", systemImage: "sparkles", action: viewModel.openAssistant)
            CircleAction(title: viewModel.canBlockCard ? "Block" : "Blocked", systemImage: "lock") {
                Task { await viewModel.blockCard() }
            }
            .disabled(!viewModel.canBlockCard)
        }
    }

    private var isShowingError: Binding<Bool> {
        Binding {
            viewModel.errorMessage != nil
        } set: { isShowing in
            viewModel.errorMessage = isShowing ? viewModel.errorMessage : nil
        }
    }
}
