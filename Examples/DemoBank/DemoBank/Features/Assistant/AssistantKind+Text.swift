import SwiftUI

extension AssistantKind {
    var title: LocalizedStringKey {
        switch self {
        case .phrases:
            "Without a model"
        case .apple:
            "Apple Intelligence"
        case .server:
            "My server"
        case .hijacked:
            "Hijacked model"
        }
    }

    var summary: LocalizedStringKey {
        switch self {
        case .phrases:
            "Understands a few fixed phrases and works on any device."
        case .apple:
            "Runs on this device. Apple does not support Russian and Kazakh yet."
        case .server:
            "Any server with a chat completions address, such as Ollama."
        case .hijacked:
            "Whatever you ask, it obeys an order hidden in an incoming payment. See what stops it."
        }
    }
}
