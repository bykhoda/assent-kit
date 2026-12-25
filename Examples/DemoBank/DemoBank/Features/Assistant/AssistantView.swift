import SwiftUI

struct AssistantView: View {
    @Bindable var viewModel: AssistantViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.bubbles) { bubble in
                        BubbleView(bubble: bubble)
                    }
                    if viewModel.isResponding {
                        ProgressView()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding()
            }
            .defaultScrollAnchor(.bottom, for: .sizeChanges)
            .overlay {
                if viewModel.bubbles.isEmpty {
                    ContentUnavailableView {
                        Label("Ask for something", systemImage: "sparkles")
                    } description: {
                        Text(viewModel.kind.summary)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                AssistantInput(viewModel: viewModel)
            }
            .navigationTitle("Assistant")
            .toolbar {
                Button("Settings", systemImage: "gearshape", action: viewModel.openSettings)
            }
        }
    }
}
