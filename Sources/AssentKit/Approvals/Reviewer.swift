/// Shows a review to a person and returns their answer.
///
/// A reviewer is trusted: it must not answer on its own. Anything short of a clear yes is ``Decision/decline``.
/// When the task is cancelled, take the review off the screen and return.
public protocol Reviewer: Sendable {
    /// - Parameters:
    ///   - review: What to show, already cleaned of characters that hide or reorder text.
    ///   - provenance: Where the proposal came from. Say so when a model had read untrusted content.
    func decision(on review: Review, from provenance: Provenance) async throws -> Decision
}
