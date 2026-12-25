import Foundation

/// Proof that a person approved this exact plan.
///
/// The initializer is not public, so code outside the library cannot make one, and the type is not copyable,
/// so one approval cannot be spent twice. Make the functions that do the real work ask for it:
///
/// ```swift
/// func transfer(_ approval: consuming Approval<TransferPlan>) async throws -> TransferReceipt
/// ```
public struct Approval<Plan: Sendable>: ~Copyable, Sendable {
    public let plan: Plan

    /// Send this with the request so that a retry on the network does not repeat the action.
    public let idempotencyKey: UUID

    package init(plan: Plan, idempotencyKey: UUID) {
        self.plan = plan
        self.idempotencyKey = idempotencyKey
    }
}
