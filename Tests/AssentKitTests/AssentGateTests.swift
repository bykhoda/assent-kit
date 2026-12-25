@testable import AssentKit
import AssentTesting
import Foundation
import Testing

@Suite("Gate")
struct AssentGateTests {
    @Test("Carries out exactly the plan the person approved")
    func performsApprovedPlan() async throws {
        let bench = Bench()
        let action = TransferAction()
        let proposal = Proposal(TransferArguments(), provenance: .person)

        let receipt = try await bench.run(action, proposal: proposal)

        #expect(receipt == TransferReceipt(plan: TransferPlan(), idempotencyKey: proposal.id))
        #expect(await action.ledger.receipts == [receipt])
        #expect(await bench.reviewer.reviews == [action.review])
        #expect(await bench.authenticator.reasons == ["Transfer"])
    }

    @Test("Records the approval before the action and the result after it")
    func recordsApproval() async throws {
        let bench = Bench()
        let action = TransferAction()
        let proposal = Proposal(TransferArguments(), provenance: .assistant)

        try await bench.run(action, proposal: proposal)

        let entry = { (event: JournalEntry.Event) in
            JournalEntry(proposalID: proposal.id, action: "transfer", provenance: .assistant, date: Bench.date, event: event)
        }
        #expect(await bench.journal.entries == [entry(.approved(action.review, authenticated: true)), entry(.performed)])
    }

    @Test("Does nothing when the person declines")
    func declined() async {
        let bench = Bench(reviewer: ReviewerSpy(.decline))
        let action = TransferAction()

        #expect(await bench.reasonForStopping(action) == .declined)
        #expect(await action.ledger.receipts.isEmpty)
        #expect(await bench.authenticator.reasons.isEmpty)
        #expect(await bench.events == [.stopped(.declined, action.review)])
    }

    @Test("Does nothing when the person cannot prove who they are")
    func notAuthenticated() async {
        let bench = Bench(authenticator: AuthenticatorSpy(failure: TransferFailure()))
        let action = TransferAction()

        #expect(await bench.reasonForStopping(action) == .authenticationFailed)
        #expect(await action.ledger.receipts.isEmpty)
        #expect(await bench.events == [.stopped(.authenticationFailed, action.review)])
    }

    @Test("Does nothing when the review cannot be shown")
    func reviewerFails() async {
        let bench = Bench(reviewer: ReviewerSpy { _ in throw TransferFailure() })
        let action = TransferAction()

        #expect(await bench.reasonForStopping(action) == .reviewFailed)
        #expect(await action.ledger.receipts.isEmpty)
    }

    @Test("Never asks about a forbidden plan")
    func forbidden() async {
        let bench = Bench()
        let action = TransferAction(requirement: .forbidden("Over the limit"))

        do {
            try await bench.run(action)
            Issue.record("A forbidden plan was carried out")
        } catch {
            #expect(error.reason == .forbidden)
            #expect(error.message == "Over the limit")
        }
        #expect(await bench.reviewer.reviews.isEmpty)
        #expect(await action.ledger.receipts.isEmpty)
        #expect(await bench.events == [.stopped(.forbidden, nil)])
    }

    @Test("Stops when planning fails")
    func planningFails() async {
        let bench = Bench()
        let action = TransferAction(ledger: TransferLedger(plans: [.failure(TransferFailure())]))

        do {
            try await bench.run(action)
            Issue.record("An action without a plan was carried out")
        } catch {
            #expect(error.reason == .planningFailed)
            #expect(error.underlying as? TransferFailure == TransferFailure())
        }
        #expect(await bench.reviewer.reviews.isEmpty)
        #expect(await bench.events == [.stopped(.planningFailed, nil)])
    }

    @Test("Stops when the plan changes while the person is reading it")
    func planChanges() async {
        let bench = Bench()
        let ledger = TransferLedger(plans: [.success(TransferPlan()), .success(TransferPlan(account: "KZ-6666"))])

        #expect(await bench.reasonForStopping(TransferAction(ledger: ledger)) == .planChanged)
        #expect(await ledger.receipts.isEmpty)
    }

    @Test("Refuses a review with nothing to read", arguments: [
        Review(title: "\u{200B}"),
        Review(title: "Transfer", headline: "\n"),
        Review(title: "Transfer", fields: [ReviewField("", "KZ-0001")]),
        Review(title: "Transfer", fields: [ReviewField("To", "\u{202E}")]),
        Review(title: "Transfer", warnings: [""]),
        Review(title: "Transfer", approveLabel: " "),
    ])
    func unreadableReview(review: Review) async {
        let bench = Bench()

        #expect(await bench.reasonForStopping(TransferAction(review: review)) == .unreadableReview)
        #expect(await bench.reviewer.reviews.isEmpty)
    }

    @Test("Skips authentication only when the action asks for that and the proposal is trusted", arguments: [
        (Provenance.person, 0),
        (.assistant, 0),
        (.model(readUntrustedContent: false), 0),
        (.model(readUntrustedContent: true), 1),
    ])
    func reviewOnly(provenance: Provenance, authentications: Int) async throws {
        let bench = Bench()
        let action = TransferAction(requirement: .review)

        try await bench.run(action, proposal: Proposal(TransferArguments(), provenance: provenance))

        #expect(await bench.authenticator.reasons.count == authentications)
        #expect(await bench.reviewer.provenances == [provenance])
        #expect(await bench.events.first == .approved(action.review, authenticated: authentications == 1))
    }

    @Test("Asks for authentication unless the action says otherwise")
    func defaultRequirement() {
        struct Minimal: GuardedAction {
            let name: ActionName = "minimal"

            func plan(for arguments: Int) -> Int {
                arguments
            }

            func review(of plan: Int) -> Review {
                Review(title: "Minimal")
            }

            func perform(_ approval: consuming Approval<Int>) {}
        }

        #expect(Minimal().requirement(for: 1) == .reviewAndAuthentication)
    }

    @Test("An approval that cannot be recorded is not carried out")
    func journalFails() async {
        let gate = AssentGate(journal: FailingJournal())
        let action = TransferAction()
        let channel = ApprovalChannel(reviewer: ReviewerSpy(), authenticator: AuthenticatorSpy())

        let proposal = Proposal(TransferArguments(), provenance: .person)

        for _ in 0..<2 {
            do {
                _ = try await gate.run(action, proposal: proposal, through: channel)
                Issue.record("An unrecorded approval was carried out")
            } catch {
                #expect(error.reason == .journalUnavailable)
                #expect(error.underlying is FailingJournal.Failure)
            }
        }
        #expect(await action.ledger.receipts.isEmpty)
    }

    @Test("A failure after the approval is reported as possibly done")
    func performFails() async {
        let bench = Bench()
        let action = TransferAction(failure: TransferFailure())

        do {
            try await bench.run(action)
            Issue.record("A failure was lost")
        } catch {
            #expect(error.reason == .performFailed)
            #expect(error.mayHaveTakenEffect)
            #expect(error.underlying is TransferFailure)
        }
        #expect(await bench.events == [.approved(action.review, authenticated: true), .stopped(.performFailed, nil)])
    }

    @Test("Uses the real time when none is given")
    func defaultDate() async throws {
        let journal = InMemoryJournal()
        let channel = ApprovalChannel(reviewer: ReviewerSpy(), authenticator: AuthenticatorSpy())
        let start = Date()

        _ = try await AssentGate(journal: journal)
            .run(TransferAction(), proposal: Proposal(TransferArguments(), provenance: .person), through: channel)

        let dates = await journal.entries.map(\.date)
        #expect(dates.count == 2)
        #expect(dates.allSatisfy { (start...Date()).contains($0) })
    }
}
