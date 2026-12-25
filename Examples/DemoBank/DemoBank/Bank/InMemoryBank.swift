import AssentKit
import Foundation

actor InMemoryBank: Bank {
    private var currentBalance: Money
    private var paymentCard: PaymentCard
    private var history: [BankOperation]
    private var completed: Set<UUID> = []

    private let addressBook: [Contact]

    init(balance: Money, card: PaymentCard, contacts: [Contact], operations: [BankOperation]) {
        currentBalance = balance
        paymentCard = card
        addressBook = contacts
        history = operations
    }

    func balance() -> Money {
        currentBalance
    }

    func card() -> PaymentCard {
        paymentCard
    }

    func contacts() -> [Contact] {
        addressBook
    }

    func operations() -> [BankOperation] {
        history
    }

    func transfer(_ approval: consuming Approval<TransferPlan>) throws -> Money {
        let plan = approval.plan
        guard !completed.contains(approval.idempotencyKey) else {
            return currentBalance
        }
        guard plan.amount <= currentBalance else {
            throw BankError.notEnoughMoney
        }
        completed.insert(approval.idempotencyKey)
        currentBalance -= plan.amount
        history.insert(
            BankOperation(
                id: approval.idempotencyKey,
                date: Date(),
                category: .person,
                counterparty: plan.recipientText,
                change: Money(-plan.amount.amount),
                note: plan.note
            ),
            at: 0
        )
        return currentBalance
    }

    func blockCard(_ approval: consuming Approval<BlockCardPlan>) {
        paymentCard.isBlocked = true
    }
}
