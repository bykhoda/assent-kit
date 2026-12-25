import AssentKit

extension AssentError {
    /// What the person is told. The model gets `explanationForModel` instead.
    var text: String {
        switch reason {
        case .declined, .cancelled:
            String(localized: "Cancelled. Nothing was done.")
        case .paused:
            String(localized: "You declined several requests in a row, so the assistant can no longer ask. Allow it again in the settings.")
        case .busy:
            String(localized: "Answer the previous request first.")
        case .forbidden:
            message?.value ?? String(localized: "This is not allowed.")
        case .authenticationFailed:
            String(localized: "Your identity was not confirmed. Nothing was done.")
        case .expired, .planChanged:
            String(localized: "The details are out of date. Nothing was done, try again.")
        case .performFailed:
            String(localized: "The bank did not answer in time. Check your operations before you try again.")
        case .alreadyApproved, .planningFailed, .unreadableReview, .reviewFailed, .journalUnavailable:
            String(localized: "This did not work. Nothing was done.")
        }
    }
}
