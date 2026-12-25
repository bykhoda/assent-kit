import AssentKit

struct PhraseAssistant: Assistant {
    let bank: any Bank
    let context: ActionContext

    func respond(to text: String) async throws -> String {
        do {
            switch Phrase(text) {
            case let .transfer(arguments):
                return try await run(TransferAction(bank: bank), arguments).text
            case .blockCard:
                return try await run(BlockCardAction(bank: bank), BlockCardArguments(lastDigits: nil))
            case nil:
                return String(
                    localized: "Without a model I understand “send Mum 5000” and “block the card”. Choose a model in the settings."
                )
            }
        } catch let error as AssentError where error.underlying is ProposalProblem {
            return String(localized: "I could not prepare this. Check the name and the amount.")
        }
    }

    private func run<Action: GuardedAction>(_ action: Action, _ arguments: Action.Arguments) async throws -> Action.Receipt {
        try await context.gate.run(action, proposal: Proposal(arguments, provenance: .person), through: context.channel)
    }
}
