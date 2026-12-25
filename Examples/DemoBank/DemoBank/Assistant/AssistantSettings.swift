import Foundation

struct AssistantSettings: Hashable, Sendable {
    var kind = AssistantKind.phrases
    var serverAddress = "http://localhost:11434/v1/chat/completions"
    var serverModel = "qwen3:8b"

    var endpoint: URL? {
        URL(string: serverAddress).flatMap { $0.host() == nil ? nil : $0 }
    }
}
