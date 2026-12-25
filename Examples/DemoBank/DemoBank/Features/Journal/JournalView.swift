import SwiftUI

struct JournalView: View {
    let viewModel: JournalViewModel

    var body: some View {
        NavigationStack {
            List(Array(viewModel.entries.enumerated()), id: \.offset) { _, entry in
                JournalRow(entry: entry)
            }
            .overlay {
                if viewModel.hasFailed {
                    ContentUnavailableView("The journal could not be read", systemImage: "lock.doc")
                } else if viewModel.entries.isEmpty {
                    ContentUnavailableView(
                        "Nothing yet",
                        systemImage: "list.bullet.clipboard",
                        description: Text("Everything an assistant asks for is recorded here, with your answer.")
                    )
                }
            }
            .navigationTitle("Journal")
            .refreshable { await viewModel.load() }
            .task { await viewModel.load() }
        }
    }
}
