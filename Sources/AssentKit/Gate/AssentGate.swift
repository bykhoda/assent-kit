import Foundation

/// The only place where an ``Approval`` is made.
///
/// Create one gate for the whole app and pass it to everything that can propose an action, so that requests
/// from a chat, from Siri and from the interface are asked about one at a time.
public actor AssentGate {
    private let journal: any Journal
    private let limits: GateLimits
    private let startStopwatch: @Sendable () -> Stopwatch
    private let now: @Sendable () -> Date

    private var isBusy = false
    private var declinesInARow = 0
    private var approvedProposals: Set<UUID> = []

    public init(
        journal: any Journal,
        limits: GateLimits = .standard,
        clock: some Clock<Duration> = ContinuousClock(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.journal = journal
        self.limits = limits
        startStopwatch = { Stopwatch.started(on: clock) }
        self.now = now
    }

    /// `true` after the person declined several requests in a row.
    public var isPaused: Bool {
        declinesInARow >= limits.declinesBeforePause
    }

    /// Lets requests through again. Call this only from something the person did themselves, never for a model.
    public func resume() {
        declinesInARow = 0
    }

    /// Plans the action, asks the person, and carries the plan out if they approve it.
    public func run<Action: GuardedAction>(
        _ action: Action,
        proposal: Proposal<Action.Arguments>,
        through channel: ApprovalChannel
    ) async throws(AssentError) -> Action.Receipt {
        try checkAdmission(of: proposal.id)
        isBusy = true
        defer { isBusy = false }

        let approval = try await approve(action, proposal: proposal, through: channel)
        do {
            let receipt = try await action.perform(approval)
            await recordOutcome(.performed, of: action.name, proposal: proposal.id, provenance: proposal.provenance)
            return receipt
        } catch {
            await recordOutcome(
                .stopped(.performFailed, nil),
                of: action.name,
                proposal: proposal.id,
                provenance: proposal.provenance
            )
            throw AssentError(.performFailed, underlying: error)
        }
    }
}

private extension AssentGate {
    func checkAdmission(of proposal: UUID) throws(AssentError) {
        guard !isBusy else {
            throw AssentError(.busy)
        }
        guard !isPaused else {
            throw AssentError(.paused)
        }
        guard !approvedProposals.contains(proposal) else {
            throw AssentError(.alreadyApproved)
        }
    }

    func approve<Action: GuardedAction>(
        _ action: Action,
        proposal: Proposal<Action.Arguments>,
        through channel: ApprovalChannel
    ) async throws(AssentError) -> Approval<Action.Plan> {
        var review: Review?
        do throws(AssentError) {
            let plan = try await makePlan(action, for: proposal.arguments)
            let requirement = action.requirement(for: plan).raised(for: proposal.provenance)
            if case let .forbidden(message) = requirement {
                throw AssentError(.forbidden, message: message)
            }
            let shown = action.review(of: plan)
            review = shown
            try await ask(about: shown, from: proposal.provenance, requirement: requirement, through: channel)
            guard try await makePlan(action, for: proposal.arguments) == plan else {
                throw AssentError(.planChanged)
            }
            guard !Task.isCancelled else {
                throw AssentError(.cancelled)
            }
            try await recordApproval(of: shown, requirement: requirement, action: action.name, proposal: proposal)
            return Approval(plan: plan, idempotencyKey: proposal.id)
        } catch {
            await recordOutcome(
                .stopped(error.reason, review),
                of: action.name,
                proposal: proposal.id,
                provenance: proposal.provenance
            )
            throw error
        }
    }

    func makePlan<Action: GuardedAction>(
        _ action: Action,
        for arguments: Action.Arguments
    ) async throws(AssentError) -> Action.Plan {
        do {
            return try await action.plan(for: arguments)
        } catch {
            throw failure(.planningFailed, error)
        }
    }

    func ask(
        about review: Review,
        from provenance: Provenance,
        requirement: Requirement,
        through channel: ApprovalChannel
    ) async throws(AssentError) {
        guard review.isReadable else {
            throw AssentError(.unreadableReview)
        }
        let stopwatch = startStopwatch()
        guard try await decision(on: review, from: provenance, by: channel.reviewer, on: stopwatch) == .approve else {
            declinesInARow += 1
            throw AssentError(.declined)
        }
        declinesInARow = 0
        if requirement == .reviewAndAuthentication {
            try await authenticate(reason: review.title, with: channel.authenticator)
        }
        guard stopwatch.elapsed() <= limits.reviewLifetime else {
            throw AssentError(.expired)
        }
    }

    /// A review nobody answers is withdrawn when its time is up, so it cannot block the gate.
    func decision(
        on review: Review,
        from provenance: Provenance,
        by reviewer: any Reviewer,
        on stopwatch: Stopwatch
    ) async throws(AssentError) -> Decision {
        let lifetime = limits.reviewLifetime
        let answer: Decision?
        do {
            answer = try await withThrowingTaskGroup(of: Decision?.self) { group in
                defer { group.cancelAll() }
                group.addTask {
                    try await reviewer.decision(on: review, from: provenance)
                }
                group.addTask {
                    try await stopwatch.sleep(lifetime)
                    return nil
                }
                guard let first = try await group.next() else {
                    return nil
                }
                return first
            }
        } catch {
            throw failure(.reviewFailed, error)
        }
        guard !Task.isCancelled else {
            throw AssentError(.cancelled)
        }
        guard let answer else {
            throw AssentError(.expired)
        }
        return answer
    }

    func authenticate(reason: DisplayText, with authenticator: any Authenticator) async throws(AssentError) {
        do {
            try await authenticator.authenticate(reason: reason)
        } catch {
            throw failure(.authenticationFailed, error)
        }
    }

    func failure(_ reason: AssentError.Reason, _ error: any Error) -> AssentError {
        error is CancellationError ? AssentError(.cancelled) : AssentError(reason, underlying: error)
    }

    func recordApproval<Arguments: Sendable>(
        of review: Review,
        requirement: Requirement,
        action: ActionName,
        proposal: Proposal<Arguments>
    ) async throws(AssentError) {
        let entry = JournalEntry(
            proposalID: proposal.id,
            action: action,
            provenance: proposal.provenance,
            date: now(),
            event: .approved(review, authenticated: requirement == .reviewAndAuthentication)
        )
        do {
            try await journal.record(entry)
        } catch {
            throw AssentError(.journalUnavailable, underlying: error)
        }
        approvedProposals.insert(proposal.id)
    }

    /// The action is already over here, so a journal that fails must not change what the caller is told.
    func recordOutcome(
        _ event: JournalEntry.Event,
        of action: ActionName,
        proposal: UUID,
        provenance: Provenance
    ) async {
        let entry = JournalEntry(proposalID: proposal, action: action, provenance: provenance, date: now(), event: event)
        try? await journal.record(entry)
    }
}
