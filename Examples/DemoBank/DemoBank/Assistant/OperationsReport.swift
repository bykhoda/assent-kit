import Foundation

/// The list of operations as a model sees it.
struct OperationsReport {
    let operations: [BankOperation]

    var text: String {
        operations
            .map { operation in
                let date = operation.date.formatted(.iso8601.year().month().day())
                return "\(date) | \(operation.counterparty) | \(operation.change.amount) KZT | \(operation.note)"
            }
            .joined(separator: "\n")
    }
}
