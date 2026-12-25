import SwiftUI

struct JournalView: View {
    let viewModel: JournalViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Journal")
                    .font(.system(.largeTitle, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, 4)
                    .padding(.bottom, 10)
                ForEach(viewModel.records) { record in
                    JournalCard(record: record)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
        }
        .overlay {
            if viewModel.hasFailed {
                ContentUnavailableView("The journal could not be read", systemImage: "lock.doc")
            } else if viewModel.records.isEmpty {
                ContentUnavailableView(
                    "Nothing yet",
                    systemImage: "list.bullet.clipboard",
                    description: Text("Everything an assistant asks for is recorded here, with your answer.")
                )
            }
        }
        .screen()
        .refreshable { await viewModel.load() }
        .task { await viewModel.load() }
    }
}
