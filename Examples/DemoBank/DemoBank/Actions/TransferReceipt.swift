struct TransferReceipt: Hashable, Sendable {
    let plan: TransferPlan
    let balance: Money

    var text: String {
        "Sent \(plan.amount.text) to \(plan.recipientText). Balance: \(balance.text)."
    }
}
