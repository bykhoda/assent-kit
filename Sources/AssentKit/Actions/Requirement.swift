/// What has to happen before a plan is carried out. There is deliberately no way to ask for nothing.
public enum Requirement: Hashable, Sendable {
    /// The person reads the review and approves it.
    ///
    /// Raised to ``reviewAndAuthentication`` when the proposal came from a model that had read untrusted content.
    case review

    /// The person approves the review and then proves who they are.
    case reviewAndAuthentication

    /// The plan is never carried out, whatever the person says.
    case forbidden(DisplayText)
}

extension Requirement {
    func raised(for provenance: Provenance) -> Self {
        self == .review && provenance.mayBeInjected ? .reviewAndAuthentication : self
    }
}
