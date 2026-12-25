/// Shows a review to a person and returns their answer.
///
/// A reviewer is trusted: it must not answer on its own. Anything short of a clear yes is ``Decision/decline``.
public protocol Reviewer: Sendable {
    func decision(on review: Review) async throws -> Decision
}
