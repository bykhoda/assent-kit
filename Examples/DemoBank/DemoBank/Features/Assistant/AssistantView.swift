import SwiftUI

struct AssistantView: View {
    let viewModel: AssistantViewModel

    @FocusState private var isEditing: Bool

    var body: some View {
        ScrollView {
            if viewModel.bubbles.isEmpty {
                welcome
            } else {
                conversation
            }
        }
        .defaultScrollAnchor(.bottom, for: .sizeChanges)
        .dismissesKeyboard($isEditing)
        .safeAreaBar(edge: .top) {
            Button(action: viewModel.openSettings) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                    Text(viewModel.kind.title)
                    Image(systemName: "chevron.down").font(.caption2.weight(.bold))
                }
                .font(.subheadline.weight(.medium))
            }
            .buttonStyle(.glass)
            .accessibilityIdentifier("assistant.kind")
            .padding(.top, 8)
        }
        .safeAreaBar(edge: .bottom) {
            AssistantInput(viewModel: viewModel, isEditing: $isEditing)
        }
        .screen()
    }

    private var welcome: some View {
        VStack(spacing: 10) {
            Text("What should I do?")
                .font(.system(.largeTitle, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            Text(viewModel.kind.summary)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.bottom, 22)
            ForEach(viewModel.suggestions) { suggestion in
                SuggestionCard(suggestion: suggestion) {
                    Task { await viewModel.choose(suggestion) }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 72)
    }

    private var conversation: some View {
        LazyVStack(spacing: 10) {
            ForEach(viewModel.bubbles) { bubble in
                BubbleView(bubble: bubble)
            }
            if viewModel.isResponding {
                ProgressView()
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .card()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(16)
    }
}
