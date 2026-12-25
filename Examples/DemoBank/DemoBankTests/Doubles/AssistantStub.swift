@testable import DemoBank

struct AssistantStub: Assistant {
    var answer: @Sendable (String) async throws -> String = { $0.uppercased() }

    func respond(to text: String) async throws -> String {
        try await answer(text)
    }
}

struct AssistantFactoryStub: AssistantFactory {
    var assistant: AssistantStub? = AssistantStub()

    func makeAssistant(_ settings: AssistantSettings) -> (any Assistant)? {
        assistant
    }
}

final class AssistantSettingsStoreFake: AssistantSettingsStore {
    var settings = AssistantSettings()
}
