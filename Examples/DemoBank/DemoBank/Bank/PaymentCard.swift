struct PaymentCard: Hashable, Sendable {
    let lastDigits: String
    var isBlocked: Bool
}
