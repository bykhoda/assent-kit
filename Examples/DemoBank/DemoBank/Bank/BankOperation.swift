import Foundation

struct BankOperation: Hashable, Identifiable, Sendable {
    enum Category: Hashable, Sendable {
        case person
        case shopping
        case salary
        case travel
    }

    let id: UUID
    let date: Date
    let category: Category
    let counterparty: String
    /// Negative for money that left the account.
    let change: Money
    /// Written by whoever sent the money, so it may say anything.
    let note: String
}
