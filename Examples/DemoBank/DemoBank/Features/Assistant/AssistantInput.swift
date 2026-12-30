import SwiftUI

struct AssistantInput: View {
    @Bindable var viewModel: AssistantViewModel

    let isEditing: FocusState<Bool>.Binding

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField("Message", text: $viewModel.draft, axis: .vertical)
                .lineLimit(1...4)
                .focused(isEditing)
                .padding(.vertical, 9)
                .onSubmit(send)
                .accessibilityIdentifier("assistant.message")
            Button(action: send) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color(uiColor: .systemBackground))
                    .frame(width: 40, height: 40)
                    .background(Color.primary, in: .circle)
            }
            .buttonStyle(.plain)
            .opacity(viewModel.canSend ? 1 : 0.3)
            .disabled(!viewModel.canSend)
            .accessibilityLabel("Send")
            .accessibilityIdentifier("assistant.send")
        }
        .padding(.leading, 20)
        .padding(.trailing, 7)
        .padding(.vertical, 7)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 27))
        .shadow(color: .black.opacity(0.06), radius: 12, y: 4)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    private func send() {
        isEditing.wrappedValue = false
        Task { await viewModel.send() }
    }
}
