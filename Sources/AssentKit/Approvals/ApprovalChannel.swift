/// The way a person is asked: a sheet with Face ID in the app, a spoken question in Siri.
public struct ApprovalChannel: Sendable {
    public let reviewer: any Reviewer
    public let authenticator: any Authenticator

    public init(reviewer: any Reviewer, authenticator: any Authenticator) {
        self.reviewer = reviewer
        self.authenticator = authenticator
    }
}
