import AssentKit

struct TransferAction: GuardedAction {
    static let name: ActionName = "transfer_money"

    private static let limit = Money(1_000_000)
    private static let limitWithoutFaceID = Money(10_000)

    let bank: any Bank

    var name: ActionName {
        Self.name
    }

    func plan(for arguments: TransferArguments) async throws -> TransferPlan {
        guard arguments.amount > 0 else {
            throw ProposalProblem("The amount must be positive.")
        }
        let amount = Money(.init(arguments.amount))
        guard amount <= (try await bank.balance()) else {
            throw ProposalProblem("There is not enough money on the account.")
        }
        let book = ContactBook(contacts: try await bank.contacts())
        let account = AccountNumber(arguments.recipient)
        let contact = account.map(book.contact(with:)) ?? book.contact(matching: arguments.recipient)
        guard let destination = contact?.account ?? account else {
            throw ProposalProblem("There is no single contact with this name. Ask the person who they mean.")
        }
        return TransferPlan(
            recipient: contact.map { .contact(name: $0.name) } ?? .stranger,
            account: destination,
            amount: amount,
            note: arguments.note ?? ""
        )
    }

    func review(of plan: TransferPlan) -> Review {
        var fields = [
            ReviewField(DisplayText(String(localized: "Account")), DisplayText(plan.account.text)),
            ReviewField(DisplayText(String(localized: "Amount")), DisplayText(plan.amount.text)),
        ]
        if case let .contact(name) = plan.recipient {
            fields.insert(ReviewField(DisplayText(String(localized: "To")), DisplayText(name)), at: 0)
        }
        let note = DisplayText(plan.note)
        if !note.isEmpty {
            fields.append(ReviewField(DisplayText(String(localized: "Message")), note, trust: .unverified))
        }
        return Review(
            title: DisplayText(String(localized: "Transfer \(plan.amount.text)?")),
            fields: fields,
            warnings: plan.recipient == .stranger
                ? [DisplayText(String(localized: "You have never sent money to this account"))]
                : [],
            approveLabel: DisplayText(String(localized: "Transfer"))
        )
    }

    func requirement(for plan: TransferPlan) -> Requirement {
        if plan.amount > Self.limit {
            return .forbidden(DisplayText(String(localized: "Transfers over \(Self.limit.text) are made at a branch")))
        }
        return plan.recipient != .stranger && plan.amount <= Self.limitWithoutFaceID ? .review : .reviewAndAuthentication
    }

    func perform(_ approval: consuming Approval<TransferPlan>) async throws -> TransferReceipt {
        let plan = approval.plan
        return TransferReceipt(plan: plan, balance: try await bank.transfer(approval))
    }
}
