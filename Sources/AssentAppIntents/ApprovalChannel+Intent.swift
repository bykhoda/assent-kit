#if canImport(AppIntents)
import AppIntents
import AssentKit

@available(iOS 18, macOS 15, visionOS 2, *)
extension ApprovalChannel {
    /// Asks inside the intent that is running. Create it in `perform()` and pass `self`.
    public static func intent<Intent: AppIntent>(
        _ intent: Intent,
        actionName: ConfirmationActionName = .continue
    ) -> Self {
        Self(
            reviewer: IntentReviewer(intent, actionName: actionName),
            authenticator: IntentAuthenticator<Intent>()
        )
    }
}
#endif
