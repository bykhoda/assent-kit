import AssentKit

struct ChatRequest: Encodable {
    let model: String
    let messages: [ChatMessage]
    let tools: [ChatTool]?
    let stream = false

    init(model: String, messages: [ChatMessage], tools: [ToolDefinition]) {
        self.model = model
        self.messages = messages
        self.tools = tools.isEmpty ? nil : tools.map(ChatTool.init)
    }
}
