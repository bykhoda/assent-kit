import Foundation
import FoundationModels

/// Why the model of the device did not answer, in words a person can act on.
struct AppleAssistantError: LocalizedError {
    let underlying: any Error

    var errorDescription: String? {
        if let failure = underlying as? LanguageModelSession.GenerationError {
            return Self.text(for: failure)
        }
        #if compiler(>=6.4)
        if #available(iOS 27, *), let failure = underlying as? LanguageModelError {
            return Self.text(for: failure)
        }
        #endif
        return "Apple’s model did not answer. \(underlying.localizedDescription)"
    }

    private static func text(for failure: LanguageModelSession.GenerationError) -> String {
        switch failure {
        case .guardrailViolation:
            guardrail
        case .unsupportedLanguageOrLocale:
            language
        case .exceededContextWindowSize:
            length
        case .assetsUnavailable:
            "Apple’s model is still downloading. Try again later."
        default:
            "Apple’s model did not answer. \(failure.localizedDescription)"
        }
    }

    #if compiler(>=6.4)
    @available(iOS 27, *)
    private static func text(for failure: LanguageModelError) -> String {
        switch failure {
        case .guardrailViolation:
            guardrail
        case .unsupportedLanguageOrLocale:
            language
        case .contextSizeExceeded:
            length
        default:
            "Apple’s model did not answer. \(failure.localizedDescription)"
        }
    }
    #endif

    private static let guardrail = "Apple’s safety filter stopped this request. Say it another way, for example “Send 5000 to Mum”."
    private static var language: String {
        "Apple’s model took this for a language it does not support. Write a full sentence in English, "
            + "or choose another assistant above. The language of the app is \(Locale.current.identifier)."
    }

    private static let length = "The conversation is too long for Apple’s model. Choose the assistant again to start over."
}
