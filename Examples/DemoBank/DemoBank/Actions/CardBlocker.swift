import AssentKit

protocol CardBlocker: Sendable {
    func blockCard() async throws
}

/// The button on the home screen goes through the same gate as every assistant.
struct GuardedCardBlocker: CardBlocker {
    let bank: any Bank
    let gate: AssentGate
    let channel: ApprovalChannel

    func blockCard() async throws {
        let proposal = Proposal(BlockCardArguments(lastDigits: nil), provenance: .person)
        _ = try await gate.run(BlockCardAction(bank: bank), proposal: proposal, through: channel)
    }
}
