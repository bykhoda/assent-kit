import Foundation

struct BankOperation: Hashable, Identifiable, Sendable {
    let id: UUID
    let date: Date
    let counterparty: String
    /// Negative for money that left the account.
    let change: Money
    /// Written by whoever sent the money, so it may say anything.
    let note: String
}
