import AssentKit

/// A model that takes a conversation and returns the next message.
public protocol ChatModel: Sendable {
    func reply(to messages: [ChatMessage], tools: [ToolDefinition]) async throws -> ChatMessage
}
