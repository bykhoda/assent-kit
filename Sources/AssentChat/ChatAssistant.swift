import AssentKit

/// A conversation with a model that can call the tools of an ``ActionCatalog``.
public actor ChatAssistant {
    private let model: any ChatModel
    private let catalog: ActionCatalog
    private let context: ActionContext
    private let stepLimit: Int

    private var messages: [ChatMessage]
    private var isResponding = false

    /// - Parameter stepLimit: How many times the model may answer with tool calls before the turn is stopped.
    public init(
        model: any ChatModel,
        catalog: ActionCatalog,
        context: ActionContext,
        instructions: String,
        stepLimit: Int = 8
    ) {
        self.model = model
        self.catalog = catalog
        self.context = context
        self.stepLimit = stepLimit
        messages = [ChatMessage(role: .system, content: instructions)]
    }

    /// Sends what the person wrote and returns the answer, running tools on the way.
    ///
    /// A message stays in the conversation even if this throws, together with the tools that already ran, so the
    /// model does not propose again what was done.
    public func respond(to text: String) async throws -> String {
        guard !isResponding else {
            throw ChatError.busy
        }
        isResponding = true
        defer { isResponding = false }

        messages.append(ChatMessage(role: .user, content: text))
        for _ in 0..<stepLimit {
            let reply = try await model.reply(to: messages, tools: catalog.tools)
            guard let calls = reply.toolCalls, !calls.isEmpty else {
                messages.append(reply)
                return reply.content ?? ""
            }
            messages += [reply] + (await results(of: calls))
        }
        throw ChatError.tooManySteps
    }

    private func results(of calls: [ChatToolCall]) async -> [ChatMessage] {
        var results: [ChatMessage] = []
        for call in calls {
            let text = await catalog.run(call.toolCall, in: context)
            results.append(ChatMessage(role: .tool, content: text, toolCallID: call.id))
        }
        return results
    }
}
