#if canImport(AppIntents)
import AppIntents
import AssentKit

/// Asks for approval in Siri, Shortcuts or Spotlight, wherever the intent was started.
@available(iOS 18, macOS 15, visionOS 2, *)
public struct IntentReviewer<Intent: AppIntent>: Reviewer {
    private let intent: Intent
    private let actionName: ConfirmationActionName

    public init(_ intent: Intent, actionName: ConfirmationActionName = .continue) {
        self.intent = intent
        self.actionName = actionName
    }

    public func decision(on review: Review, from provenance: Provenance) async throws -> Decision {
        do {
            try await intent.requestConfirmation(actionName: actionName, dialog: "\(review.spokenText)")
            return .approve
        } catch {
            return .decline
        }
    }
}
#endif
