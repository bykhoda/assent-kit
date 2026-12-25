import AssentKit
import Foundation

struct TransferArguments: Codable, Hashable {
    var recipient = "Mum"
    var amount = 5_000
}

struct TransferPlan: Hashable {
    var account = "KZ-0001"
    var amount = 5_000
}

struct TransferReceipt: Hashable {
    let plan: TransferPlan
    let idempotencyKey: UUID
}

struct TransferFailure: Error, Hashable {}

actor TransferLedger {
    private(set) var receipts: [TransferReceipt] = []
    private var plans: [Result<TransferPlan, any Error>]

    init(plans: [Result<TransferPlan, any Error>] = [.success(TransferPlan())]) {
        self.plans = plans
    }

    func nextPlan() throws -> TransferPlan {
        try (plans.count > 1 ? plans.removeFirst() : plans[0]).get()
    }

    func transfer(_ approval: consuming Approval<TransferPlan>) -> TransferReceipt {
        let receipt = TransferReceipt(plan: approval.plan, idempotencyKey: approval.idempotencyKey)
        receipts.append(receipt)
        return receipt
    }
}

struct TransferAction: GuardedAction {
    let name: ActionName = "transfer"

    var ledger = TransferLedger()
    var requirement = Requirement.reviewAndAuthentication
    var review = Review(title: "Transfer", fields: [ReviewField("To", "KZ-0001")])
    var failure: (any Error)?

    func plan(for arguments: TransferArguments) async throws -> TransferPlan {
        try await ledger.nextPlan()
    }

    func review(of plan: TransferPlan) -> Review {
        review
    }

    func requirement(for plan: TransferPlan) -> Requirement {
        requirement
    }

    func perform(_ approval: consuming Approval<TransferPlan>) async throws -> TransferReceipt {
        let receipt = await ledger.transfer(approval)
        if let failure {
            throw failure
        }
        return receipt
    }
}
