import AssentChat
import AssentKit
import AssentTesting
import Foundation
import Testing

@Suite("Chat assistant")
struct ChatAssistantTests {
    private struct Note: Decodable {
        let text: String?
    }

    private func assistant(_ model: ScriptedModel, stepLimit: Int = 8) -> ChatAssistant {
        var catalog = ActionCatalog()
        catalog.addReader(ToolDefinition(name: "echo", description: "Echoes", parameters: .object([]))) { (note: Note) in
            note.text ?? "empty"
        }
        let context = ActionContext(
            gate: AssentGate(journal: InMemoryJournal()),
            channel: ApprovalChannel(reviewer: ReviewerSpy(), authenticator: AuthenticatorSpy())
        )
        return ChatAssistant(model: model, catalog: catalog, context: context, instructions: "Help", stepLimit: stepLimit)
    }

    private func call(_ id: String, _ arguments: String) -> ChatToolCall {
        ChatToolCall(id: id, function: .init(name: "echo", arguments: arguments))
    }

    @Test("Answers and remembers the conversation")
    func conversation() async throws {
        let model = ScriptedModel([.text("Hello"), .text("Bye")])
        let assistant = assistant(model)

        #expect(try await assistant.respond(to: "Hi") == "Hello")
        #expect(try await assistant.respond(to: "See you") == "Bye")
        #expect(await model.conversations.last?.map(\.content) == ["Help", "Hi", "Hello", "See you"])
        #expect(await model.conversations.last?.map(\.role) == [.system, .user, .assistant, .user])
    }

    @Test("Runs every tool the model asks for and gives the results back")
    func tools() async throws {
        let calls = [call("1", #"{"text":"one"}"#), call("2", "")]
        let model = ScriptedModel([.calls(calls), .text("Done")])

        #expect(try await assistant(model).respond(to: "Go") == "Done")

        let last = try #require(await model.conversations.last)
        #expect(last.suffix(3) == [
            ChatMessage(role: .assistant, content: nil, toolCalls: calls),
            ChatMessage(role: .tool, content: "one", toolCallID: "1"),
            ChatMessage(role: .tool, content: "empty", toolCallID: "2"),
        ])
    }

    @Test("Stops a model that never answers")
    func stepLimit() async {
        let model = ScriptedModel(Array(repeating: .calls([call("1", "{}")]), count: 5))

        await #expect(throws: ChatError.tooManySteps) {
            try await assistant(model, stepLimit: 3).respond(to: "Go")
        }
        #expect(await model.conversations.count == 3)
    }

    @Test("Keeps what was said when the model fails")
    func failure() async throws {
        let model = ScriptedModel([.failure(ChatError.status(500)), .text("Hello")])
        let assistant = assistant(model)

        await #expect(throws: ChatError.status(500)) {
            try await assistant.respond(to: "First")
        }
        #expect(try await assistant.respond(to: "Second") == "Hello")
        #expect(await model.conversations.last?.map(\.content) == ["Help", "First", "Second"])
    }

    @Test("Handles one message at a time")
    func busy() async throws {
        let model = ReentrantModel()
        let context = ActionContext(
            gate: AssentGate(journal: InMemoryJournal()),
            channel: ApprovalChannel(reviewer: ReviewerSpy(), authenticator: AuthenticatorSpy())
        )
        let reentrant = ChatAssistant(model: model, catalog: ActionCatalog(), context: context, instructions: "")
        await model.connect(reentrant)

        _ = try await reentrant.respond(to: "Outer")

        #expect(await model.error == .busy)
    }
}

private actor ScriptedModel: ChatModel {
    enum Step {
        case text(String)
        case calls([ChatToolCall])
        case failure(ChatError)
    }

    private(set) var conversations: [[ChatMessage]] = []
    private var steps: [Step]

    init(_ steps: [Step]) {
        self.steps = steps
    }

    func reply(to messages: [ChatMessage], tools: [ToolDefinition]) throws -> ChatMessage {
        conversations.append(messages)
        switch steps.removeFirst() {
        case let .text(text):
            return ChatMessage(role: .assistant, content: text)
        case let .calls(calls):
            return ChatMessage(role: .assistant, content: nil, toolCalls: calls)
        case let .failure(error):
            throw error
        }
    }
}

private actor ReentrantModel: ChatModel {
    private(set) var error: ChatError?
    private var assistant: ChatAssistant?

    func connect(_ assistant: ChatAssistant) {
        self.assistant = assistant
    }

    func reply(to messages: [ChatMessage], tools: [ToolDefinition]) async throws -> ChatMessage {
        do {
            _ = try await assistant?.respond(to: "Inner")
        } catch let error as ChatError {
            self.error = error
        }
        return ChatMessage(role: .assistant, content: nil)
    }
}
