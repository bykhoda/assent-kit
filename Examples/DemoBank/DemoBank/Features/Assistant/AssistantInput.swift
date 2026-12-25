import SwiftUI

struct AssistantInput: View {
    @Bindable var viewModel: AssistantViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if viewModel.bubbles.isEmpty {
                HStack {
                    ForEach(viewModel.suggestions, id: \.self) { suggestion in
                        Button(suggestion) {
                            Task { await viewModel.ask(suggestion) }
                        }
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.capsule)
                    }
                }
            }
            HStack(alignment: .bottom) {
                TextField("Message", text: $viewModel.draft, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.fill.tertiary, in: .rect(cornerRadius: 20))
                    .onSubmit(send)
                    .accessibilityIdentifier("assistant.message")
                Button("Send", systemImage: "arrow.up.circle.fill", action: send)
                    .labelStyle(.iconOnly)
                    .font(.title)
                    .disabled(!viewModel.canSend)
                    .accessibilityIdentifier("assistant.send")
            }
        }
        .padding()
        .background(.bar)
    }

    private func send() {
        Task { await viewModel.send() }
    }
}
