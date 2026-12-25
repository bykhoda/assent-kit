import AssentKit
import Foundation

public struct ChatToolCall: Hashable, Sendable, Codable {
    public struct Function: Hashable, Sendable, Codable {
        public let name: String
        public let arguments: String

        public init(name: String, arguments: String) {
            self.name = name
            self.arguments = arguments
        }
    }

    public let id: String
    public let type: String
    public let function: Function

    public init(id: String, function: Function) {
        self.id = id
        type = "function"
        self.function = function
    }
}

extension ChatToolCall {
    /// Some servers send an empty string for a tool without arguments.
    var toolCall: ToolCall {
        ToolCall(name: function.name, arguments: Data((function.arguments.isEmpty ? "{}" : function.arguments).utf8))
    }
}
