import AssentKit
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// A model behind any server that speaks the `/chat/completions` API: Ollama, vLLM, llama.cpp or a gateway.
public struct ChatCompletionsModel: ChatModel {
    public static let replySizeLimit = 1_024 * 1_024

    private let endpoint: URL
    private let model: String
    private let token: @Sendable () async throws -> String?
    private let transport: any HTTPTransport

    /// - Parameters:
    ///   - endpoint: The full address, for example `https://models.example.com/v1/chat/completions`.
    ///   - token: Called before each request. Return a short-lived token of the person, not a key shipped in the app.
    public init(
        endpoint: URL,
        model: String,
        transport: any HTTPTransport = URLSession.shared,
        token: @escaping @Sendable () async throws -> String? = { nil }
    ) {
        self.endpoint = endpoint
        self.model = model
        self.transport = transport
        self.token = token
    }

    public func reply(to messages: [ChatMessage], tools: [ToolDefinition]) async throws -> ChatMessage {
        let (data, response) = try await transport.send(request(messages: messages, tools: tools))
        guard let status = (response as? HTTPURLResponse)?.statusCode else {
            throw ChatError.malformedReply
        }
        guard status == 200 else {
            throw ChatError.status(status)
        }
        guard data.count <= Self.replySizeLimit,
              let message = try? JSONDecoder().decode(ChatResponse.self, from: data).choices.first?.message,
              message.role == .assistant else {
            throw ChatError.malformedReply
        }
        return message
    }

    private func request(messages: [ChatMessage], tools: [ToolDefinition]) async throws -> URLRequest {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = try await token() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        request.httpBody = try encoder.encode(ChatRequest(model: model, messages: messages, tools: tools))
        return request
    }
}
