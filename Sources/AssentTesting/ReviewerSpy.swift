#if DEBUG
import AssentKit

/// Answers every review the same way and remembers what it was shown.
public actor ReviewerSpy: Reviewer {
    public private(set) var reviews: [Review] = []
    public private(set) var provenances: [Provenance] = []

    private let answer: @Sendable (Review) async throws -> Decision

    public init(_ decision: Decision = .approve) {
        answer = { _ in decision }
    }

    public init(answer: @escaping @Sendable (Review) async throws -> Decision) {
        self.answer = answer
    }

    public func decision(on review: Review, from provenance: Provenance) async throws -> Decision {
        reviews.append(review)
        provenances.append(provenance)
        return try await answer(review)
    }
}
#endif
