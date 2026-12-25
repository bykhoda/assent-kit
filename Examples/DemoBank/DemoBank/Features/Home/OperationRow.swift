import SwiftUI

struct OperationRow: View {
    let operation: BankOperation

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: operation.counterparty)
                if !operation.note.isEmpty {
                    Text(verbatim: operation.note)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 16)
            Text(verbatim: operation.change.text)
                .monospacedDigit()
                .foregroundStyle(operation.change > Money(0) ? AnyShapeStyle(.green) : AnyShapeStyle(.primary))
        }
        .accessibilityElement(children: .combine)
    }
}
