#if DEBUG
import AssentKit

/// Accepts or rejects everyone and remembers the reasons it was given.
public actor AuthenticatorSpy: Authenticator {
    public private(set) var reasons: [DisplayText] = []

    private let failure: (any Error)?

    public init(failure: (any Error)? = nil) {
        self.failure = failure
    }

    public func authenticate(reason: DisplayText) throws {
        reasons.append(reason)
        if let failure {
            throw failure
        }
    }
}
#endif
