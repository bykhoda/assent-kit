import Foundation

/// A message in the format of the `/chat/completions` API that most model servers share.
public struct ChatMessage: Hashable, Sendable, Codable {
    public enum Role: String, Hashable, Sendable, Codable {
        case system
        case user
        case assistant
        case tool
    }

    private enum CodingKeys: String, CodingKey {
        case role
        case content
        case toolCalls = "tool_calls"
        case toolCallID = "tool_call_id"
    }

    public let role: Role
    public let content: String?
    public let toolCalls: [ChatToolCall]?
    public let toolCallID: String?

    public init(role: Role, content: String?, toolCalls: [ChatToolCall]? = nil, toolCallID: String? = nil) {
        self.role = role
        self.content = content
        self.toolCalls = toolCalls
        self.toolCallID = toolCallID
    }
}
