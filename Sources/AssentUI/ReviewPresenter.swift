#if canImport(SwiftUI)
import AssentKit
import Observation

/// Connects the gate to the sheet attached with `assentReview(_:)`.
///
/// Dismissing the sheet, cancelling the task and starting another review all count as a refusal.
@MainActor
@Observable
public final class ReviewPresenter {
    public private(set) var current: PresentedReview?

    @ObservationIgnored private var continuation: CheckedContinuation<Decision, Never>?

    public init() {}

    /// Answers the review on screen. Does nothing if a different one is shown by now.
    public func answer(_ decision: Decision, to id: PresentedReview.ID) {
        guard current?.id == id else {
            return
        }
        current = nil
        continuation?.resume(returning: decision)
        continuation = nil
    }
}

extension ReviewPresenter: Reviewer {
    public func decision(on review: Review, from provenance: Provenance) async -> Decision {
        if let current {
            answer(.decline, to: current.id)
        }
        let presented = PresentedReview(review: review, provenance: provenance)
        return await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                guard !Task.isCancelled else {
                    continuation.resume(returning: .decline)
                    return
                }
                self.continuation = continuation
                current = presented
            }
        } onCancel: {
            Task { @MainActor in
                self.answer(.decline, to: presented.id)
            }
        }
    }
}
#endif
