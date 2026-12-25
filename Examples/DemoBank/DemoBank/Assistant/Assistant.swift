import AssentChat

protocol Assistant: Sendable {
    func respond(to text: String) async throws -> String
}

extension ChatAssistant: Assistant {}
