import AssentKit

extension AssentError {
    /// What the person is told. The model gets `explanationForModel` instead.
    var text: String {
        switch reason {
        case .declined, .cancelled:
            "Cancelled. Nothing was done."
        case .paused:
            "You declined several requests in a row, so the assistant can no longer ask. Allow it again in the settings."
        case .busy:
            "Answer the previous request first."
        case .forbidden:
            message?.value ?? "This is not allowed."
        case .authenticationFailed:
            "Your identity was not confirmed. Nothing was done."
        case .expired, .planChanged:
            "The details are out of date. Nothing was done, try again."
        case .performFailed:
            "The bank did not answer in time. Check your operations before you try again."
        case .alreadyApproved, .planningFailed, .unreadableReview, .reviewFailed, .journalUnavailable:
            "This did not work. Nothing was done."
        }
    }
}
