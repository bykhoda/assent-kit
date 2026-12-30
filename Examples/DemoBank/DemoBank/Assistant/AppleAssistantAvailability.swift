import FoundationModels

extension SystemLanguageModel.Availability.UnavailableReason {
    var text: String {
        switch self {
        case .deviceNotEligible:
            "This device does not support Apple Intelligence. Choose another assistant above."
        case .appleIntelligenceNotEnabled:
            "Apple Intelligence is turned off. Turn it on in the Settings app of the device, or choose another assistant above."
        case .modelNotReady:
            "The device is still downloading Apple’s model. Try again later, or choose another assistant above."
        @unknown default:
            "Apple’s model is not available. Choose another assistant above."
        }
    }
}
