import AssentKit

struct ChatTool: Encodable {
    struct Function: Encodable {
        let name: String
        let description: String
        let parameters: JSONSchema
    }

    let type = "function"
    let function: Function

    init(_ tool: ToolDefinition) {
        function = Function(name: tool.name.value, description: tool.description, parameters: tool.parameters)
    }
}
