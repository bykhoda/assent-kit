import SwiftUI

struct OperationList: View {
    let operations: [BankOperation]

    var body: some View {
        if !operations.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Operations")
                    .font(.title3.weight(.semibold))
                    .padding(.horizontal, 4)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 0) {
                    ForEach(operations) { operation in
                        OperationRow(operation: operation)
                    }
                }
                .padding(.vertical, 6)
                .card()
            }
        }
    }
}
