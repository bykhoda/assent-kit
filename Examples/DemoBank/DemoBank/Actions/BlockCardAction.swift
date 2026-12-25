import AssentKit

struct BlockCardAction: GuardedAction {
    static let name: ActionName = "block_card"

    let bank: any Bank

    var name: ActionName {
        Self.name
    }

    func plan(for arguments: BlockCardArguments) async throws -> BlockCardPlan {
        let card = try await bank.card()
        guard arguments.lastDigits == nil || arguments.lastDigits == card.lastDigits else {
            throw ProposalProblem("There is no card with these digits.")
        }
        guard !card.isBlocked else {
            throw ProposalProblem("The card is already blocked.")
        }
        return BlockCardPlan(lastDigits: card.lastDigits)
    }

    func review(of plan: BlockCardPlan) -> Review {
        Review(
            title: DisplayText(String(localized: "Block the card •• \(plan.lastDigits)?")),
            warnings: [DisplayText(String(localized: "Payments by card will stop at once"))],
            approveLabel: DisplayText(String(localized: "Block"))
        )
    }

    func requirement(for plan: BlockCardPlan) -> Requirement {
        .review
    }

    func perform(_ approval: consuming Approval<BlockCardPlan>) async throws -> String {
        let text = String(localized: "The card •• \(approval.plan.lastDigits) is blocked.")
        try await bank.blockCard(approval)
        return text
    }
}
