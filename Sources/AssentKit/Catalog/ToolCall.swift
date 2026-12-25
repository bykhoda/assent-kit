import Foundation

/// A tool call exactly as a model wrote it: a name and arguments in JSON, neither of them checked.
public struct ToolCall: Hashable, Sendable {
    public let name: String
    public let arguments: Data

    public init(name: String, arguments: Data) {
        self.name = name
        self.arguments = arguments
    }
}
