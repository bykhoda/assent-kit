struct TransferPlan: Hashable, Sendable {
    enum Recipient: Hashable, Sendable {
        case contact(name: String)
        case stranger
    }

    let recipient: Recipient
    let account: AccountNumber
    let amount: Money
    let note: String
}
