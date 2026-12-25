/// Checks that the person approving is the owner of the device or the account.
public protocol Authenticator: Sendable {
    /// Returns only if the person proved who they are, and throws in every other case.
    func authenticate(reason: DisplayText) async throws
}
