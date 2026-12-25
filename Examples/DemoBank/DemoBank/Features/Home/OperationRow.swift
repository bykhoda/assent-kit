import SwiftUI

struct OperationRow: View {
    let operation: BankOperation

    private var isIncoming: Bool {
        operation.change > .zero
    }

    var body: some View {
        HStack(spacing: 12) {
            Badge(content: operation.badge, color: operation.category.color)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: operation.counterparty)
                    .font(.body.weight(.medium))
                Text(verbatim: operation.note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 12)
            Text(verbatim: operation.change.changeText)
                .font(.body.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(isIncoming ? AnyShapeStyle(.green) : AnyShapeStyle(.primary))
                .layoutPriority(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }
}

private extension BankOperation {
    var badge: Badge.Content {
        switch category {
        case .person:
            .initials(String(counterparty.split(separator: " ").prefix(2).compactMap(\.first)))
        case .shopping:
            .symbol("basket.fill")
        case .salary:
            .symbol("briefcase.fill")
        case .travel:
            .symbol("car.fill")
        }
    }
}

private extension BankOperation.Category {
    var color: Color {
        switch self {
        case .person:
            .purple
        case .shopping:
            .blue
        case .salary:
            .green
        case .travel:
            .orange
        }
    }
}
