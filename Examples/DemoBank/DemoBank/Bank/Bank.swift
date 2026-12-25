import AssentKit

/// The two methods that change something cannot be called without an approval.
protocol Bank: Sendable {
    func balance() async throws -> Money
    func card() async throws -> PaymentCard
    func contacts() async throws -> [Contact]
    func operations() async throws -> [BankOperation]
    func transfer(_ approval: consuming Approval<TransferPlan>) async throws -> Money
    func blockCard(_ approval: consuming Approval<BlockCardPlan>) async throws
}
