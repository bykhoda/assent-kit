extension AssentError.Reason {
    var explanationForModel: String {
        switch self {
        case .busy:
            "Nothing was done. The person is still looking at another request. Propose one action at a time."
        case .paused:
            "Nothing was done. The person declined several requests in a row. Do not propose anything else."
        case .alreadyApproved:
            "Nothing was done. This request was already approved once."
        case .planningFailed:
            "Nothing was done. The request could not be prepared with these arguments."
        case .forbidden:
            "Nothing was done. The app does not allow this request."
        case .unreadableReview, .reviewFailed:
            "Nothing was done. The request could not be shown to the person."
        case .declined:
            "Nothing was done. The person declined the request. Do not propose it again."
        case .expired:
            "Nothing was done. The person did not answer in time."
        case .authenticationFailed:
            "Nothing was done. The person did not confirm their identity."
        case .planChanged:
            "Nothing was done. The details changed while the person was reading them. The request can be proposed again."
        case .cancelled:
            "Nothing was done. The request was cancelled."
        case .journalUnavailable:
            "Nothing was done. The app could not record the approval."
        case .performFailed:
            "The request was approved and then failed. It may have taken effect. Do not propose it again."
        }
    }
}
