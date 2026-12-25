@testable import AssentKit
import AssentTesting
import Foundation
import Testing

@Suite("Gate admission")
struct AssentGateAdmissionTests {
    @Test("A proposal is approved at most once")
    func replay() async throws {
        let bench = Bench()
        let action = TransferAction()
        let proposal = Proposal(TransferArguments(), provenance: .assistant)

        try await bench.run(action, proposal: proposal)

        #expect(await bench.reasonForStopping(action, proposal: proposal) == .alreadyApproved)
        #expect(await action.ledger.receipts.count == 1)
        #expect(await bench.reviewer.reviews.count == 1)
    }

    @Test("A declined proposal may be shown again")
    func declinedProposalIsNotSpent() async {
        let bench = Bench(reviewer: ReviewerSpy(.decline))
        let proposal = Proposal(TransferArguments(), provenance: .person)

        #expect(await bench.reasonForStopping(proposal: proposal) == .declined)
        #expect(await bench.reasonForStopping(proposal: proposal) == .declined)
    }

    @Test("Asks about one thing at a time")
    func busy() async throws {
        let inner = InnerAttempt()
        let bench = Bench(reviewer: ReviewerSpy { _ in
            await inner.run()
            return .approve
        })
        await inner.prepare { await bench.reasonForStopping() }

        try await bench.run()

        #expect(await inner.reason == .busy)
        #expect(await bench.reasonForStopping() == nil)
    }

    @Test("Stops asking after several refusals in a row, until the person resumes")
    func paused() async {
        let bench = Bench(reviewer: ReviewerSpy(.decline), limits: GateLimits(declinesBeforePause: 2))

        #expect(await bench.reasonForStopping() == .declined)
        #expect(await !bench.gate.isPaused)
        #expect(await bench.reasonForStopping() == .declined)
        #expect(await bench.gate.isPaused)
        #expect(await bench.reasonForStopping() == .paused)
        #expect(await bench.reviewer.reviews.count == 2)

        await bench.gate.resume()

        #expect(await bench.reasonForStopping() == .declined)
    }

    @Test("An approval starts the count of refusals again")
    func approvalResetsRefusals() async {
        let answers = Answers([.decline, .approve, .decline])
        let bench = Bench(
            reviewer: ReviewerSpy { _ in await answers.next() },
            limits: GateLimits(declinesBeforePause: 2)
        )

        #expect(await bench.reasonForStopping() == .declined)
        #expect(await bench.reasonForStopping() == nil)
        #expect(await bench.reasonForStopping() == .declined)
        #expect(await !bench.gate.isPaused)
    }

    @Test("A review is valid for its lifetime and not longer", arguments: [
        (Duration.seconds(10), nil),
        (.milliseconds(10_001), .expired),
    ] as [(Duration, AssentError.Reason?)])
    func lifetime(delay: Duration, reason: AssentError.Reason?) async {
        let clock = ManualClock()
        let bench = Bench(
            reviewer: ReviewerSpy { _ in
                clock.advance(by: delay)
                return .approve
            },
            limits: GateLimits(reviewLifetime: .seconds(10)),
            clock: clock
        )

        #expect(await bench.reasonForStopping() == reason)
    }

    @Test("A person who takes their time is not cut off early")
    func slowAnswer() async {
        let bench = Bench(
            reviewer: ReviewerSpy { _ in
                for _ in 0..<1_000 where !Task.isCancelled {
                    await Task.yield()
                }
                return .approve
            },
            clock: ManualClock()
        )

        #expect(await bench.reasonForStopping() == nil)
    }

    @Test("A review nobody answers is withdrawn")
    func unanswered() async {
        let clock = ManualClock()
        let bench = Bench(
            reviewer: ReviewerSpy { _ in
                clock.advance(by: .seconds(11))
                while !Task.isCancelled {
                    await Task.yield()
                }
                return .decline
            },
            limits: GateLimits(reviewLifetime: .seconds(10), declinesBeforePause: 1),
            clock: clock
        )

        #expect(await bench.reasonForStopping() == .expired)
        #expect(await !bench.gate.isPaused)
        #expect(await bench.events.count == 1)
    }

    @Test("The usual limits are two minutes and three refusals")
    func standardLimits() {
        #expect(GateLimits.standard.reviewLifetime == .seconds(120))
        #expect(GateLimits.standard.declinesBeforePause == 3)
    }

    @Test("A cancelled task approves nothing")
    func cancelled() async {
        let bench = Bench()
        let action = TransferAction()

        let reason = await Task {
            withUnsafeCurrentTask { $0?.cancel() }
            return await bench.reasonForStopping(action)
        }.value

        #expect(reason == .cancelled)
        #expect(await action.ledger.receipts.isEmpty)
    }

    @Test("A review withdrawn by a cancelled task is not a refusal of the person")
    func cancelledWhileReading() async {
        let (shown, isShown) = AsyncStream<Void>.makeStream()
        let bench = Bench(
            reviewer: ReviewerSpy { _ in
                isShown.finish()
                while !Task.isCancelled {
                    await Task.yield()
                }
                return .decline
            },
            limits: GateLimits(declinesBeforePause: 1)
        )
        let attempt = Task { await bench.reasonForStopping() }
        for await _ in shown {}

        attempt.cancel()

        #expect(await attempt.value == .cancelled)
        #expect(await !bench.gate.isPaused)
    }

    @Test("A cancellation is not reported as a failure of whoever noticed it")
    func cancellationErrors() async {
        let planning = TransferAction(ledger: TransferLedger(plans: [.failure(CancellationError())]))
        #expect(await Bench().reasonForStopping(planning) == .cancelled)

        let reviewing = Bench(reviewer: ReviewerSpy { _ in throw CancellationError() })
        #expect(await reviewing.reasonForStopping() == .cancelled)

        let authenticating = Bench(authenticator: AuthenticatorSpy(failure: CancellationError()))
        #expect(await authenticating.reasonForStopping() == .cancelled)
    }
}

private actor InnerAttempt {
    private(set) var reason: AssentError.Reason?
    private var attempt: (@Sendable () async -> AssentError.Reason?)?

    func prepare(_ attempt: @escaping @Sendable () async -> AssentError.Reason?) {
        self.attempt = attempt
    }

    func run() async {
        let attempt = attempt
        self.attempt = nil
        reason = await attempt?() ?? reason
    }
}

private actor Answers {
    private var decisions: [Decision]

    init(_ decisions: [Decision]) {
        self.decisions = decisions
    }

    func next() -> Decision {
        decisions.removeFirst()
    }
}
