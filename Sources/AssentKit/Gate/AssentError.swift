/// Why an action was not completed.
public struct AssentError: Error {
    public enum Reason: String, Hashable, Sendable, Codable, CaseIterable {
        /// Another request is waiting for the person.
        case busy
        /// The person declined several times in a row; see ``AssentGate/resume()``.
        case paused
        /// This proposal was approved before.
        case alreadyApproved
        case planningFailed
        case forbidden
        /// The review had an empty title, label or value.
        case unreadableReview
        case reviewFailed
        case declined
        case expired
        case authenticationFailed
        /// The plan was different by the time the person had approved it.
        case planChanged
        case cancelled
        case journalUnavailable
        /// The action was started and failed. It may have taken effect.
        case performFailed
    }

    public let reason: Reason
    public let message: DisplayText?
    public let underlying: (any Error)?

    package init(_ reason: Reason, message: DisplayText? = nil, underlying: (any Error)? = nil) {
        self.reason = reason
        self.message = message
        self.underlying = underlying
    }
}

extension AssentError {
    /// `true` when nobody can say whether the action happened. Check with the server before trying again.
    public var mayHaveTakenEffect: Bool {
        reason == .performFailed
    }

    /// Something the model can act on. Details of failures stay in the app.
    public var explanationForModel: String {
        if let problem = underlying as? ProposalProblem, reason == .planningFailed {
            return "Nothing was done. \(problem.message)"
        }
        return reason.explanationForModel
    }
}
