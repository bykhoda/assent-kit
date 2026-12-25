/// What a model is told about a tool.
public struct ToolDefinition: Hashable, Sendable {
    public let name: ActionName
    public let description: String
    public let parameters: JSONSchema

    public init(name: ActionName, description: String, parameters: JSONSchema) {
        self.name = name
        self.description = description
        self.parameters = parameters
    }
}
