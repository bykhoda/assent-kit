import AssentKit
import AssentTesting
import Foundation

/// A gate with everything around it replaced.
struct Bench {
    let gate: AssentGate
    let journal: InMemoryJournal
    let reviewer: ReviewerSpy
    let authenticator: AuthenticatorSpy

    init(
        reviewer: ReviewerSpy = ReviewerSpy(),
        authenticator: AuthenticatorSpy = AuthenticatorSpy(),
        limits: GateLimits = .standard,
        clock: some Clock<Duration> = ContinuousClock()
    ) {
        journal = InMemoryJournal()
        gate = AssentGate(journal: journal, limits: limits, clock: clock) { Self.date }
        self.reviewer = reviewer
        self.authenticator = authenticator
    }

    static let date = Date(timeIntervalSince1970: 1_700_000_000)

    var channel: ApprovalChannel {
        ApprovalChannel(reviewer: reviewer, authenticator: authenticator)
    }

    @discardableResult
    func run(
        _ action: TransferAction = TransferAction(),
        proposal: Proposal<TransferArguments> = Proposal(TransferArguments(), provenance: .person)
    ) async throws(AssentError) -> TransferReceipt {
        try await gate.run(action, proposal: proposal, through: channel)
    }

    func reasonForStopping(
        _ action: TransferAction = TransferAction(),
        proposal: Proposal<TransferArguments> = Proposal(TransferArguments(), provenance: .person)
    ) async -> AssentError.Reason? {
        do {
            try await run(action, proposal: proposal)
            return nil
        } catch {
            return error.reason
        }
    }

    var events: [JournalEntry.Event] {
        get async {
            await journal.entries.map(\.event)
        }
    }
}
