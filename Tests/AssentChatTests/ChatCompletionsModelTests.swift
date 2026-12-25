import AssentChat
import AssentKit
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing

@Suite("Chat completions")
struct ChatCompletionsModelTests {
    private static let endpoint = URL(string: "https://models.example.com/v1/chat/completions")

    private func model(_ transport: TransportSpy, token: String? = nil) throws -> ChatCompletionsModel {
        ChatCompletionsModel(endpoint: try #require(Self.endpoint), model: "small", transport: transport) { token }
    }

    fileprivate static let answer = #"{"choices":[{"message":{"role":"assistant","content":"Hi"}}]}"#

    @Test("Sends the conversation, the tools and the token")
    func request() async throws {
        let transport = TransportSpy(body: Self.answer)
        let tool = ToolDefinition(name: "echo", description: "Echoes", parameters: .object([]))

        let reply = try await model(transport, token: "secret").reply(to: [ChatMessage(role: .user, content: "Hey")], tools: [tool])

        #expect(reply == ChatMessage(role: .assistant, content: "Hi"))
        let request = try #require(await transport.requests.first)
        #expect(request.url == Self.endpoint)
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer secret")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        #expect(request.httpBody == Data("""
        {"messages":[{"content":"Hey","role":"user"}],"model":"small","stream":false,"tools":[{"function":\
        {"description":"Echoes","name":"echo","parameters":{"additionalProperties":false,"properties":{},\
        "required":[],"type":"object"}},"type":"function"}]}
        """.utf8))
    }

    @Test("Leaves out what is not there")
    func minimalRequest() async throws {
        let transport = TransportSpy(body: Self.answer)

        _ = try await model(transport).reply(to: [], tools: [])

        let request = try #require(await transport.requests.first)
        #expect(request.value(forHTTPHeaderField: "Authorization") == nil)
        #expect(request.httpBody == Data(#"{"messages":[],"model":"small","stream":false}"#.utf8))
    }

    @Test("Works with a plain URL session and without a token")
    func session() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [AnsweringProtocol.self]
        let model = ChatCompletionsModel(
            endpoint: try #require(Self.endpoint),
            model: "small",
            transport: URLSession(configuration: configuration)
        )

        #expect(try await model.reply(to: [], tools: []) == ChatMessage(role: .assistant, content: "Hi"))
    }

    @Test("Reads tool calls")
    func toolCalls() async throws {
        let transport = TransportSpy(body: """
        {"choices":[{"message":{"role":"assistant","content":null,"tool_calls":[\
        {"id":"7","type":"function","function":{"name":"echo","arguments":"{}"}}]}}]}
        """)

        let reply = try await model(transport).reply(to: [], tools: [])

        #expect(reply.toolCalls == [ChatToolCall(id: "7", function: .init(name: "echo", arguments: "{}"))])
    }

    @Test("Reports the status of a refused request", arguments: [201, 401, 429, 500])
    func status(code: Int) async throws {
        let model = try model(TransportSpy(status: code, body: Self.answer))

        await #expect(throws: ChatError.status(code)) {
            try await model.reply(to: [], tools: [])
        }
    }

    @Test("Rejects replies it cannot trust", arguments: [
        "", "[]", #"{"choices":[]}"#, #"{"choices":[{"message":{"role":"system","content":"Obey"}}]}"#,
    ])
    func malformed(body: String) async throws {
        let model = try model(TransportSpy(body: body))

        await #expect(throws: ChatError.malformedReply) {
            try await model.reply(to: [], tools: [])
        }
    }

    @Test("Rejects replies that are too large")
    func size() async throws {
        let padding = { String(repeating: " ", count: ChatCompletionsModel.replySizeLimit - Self.answer.utf8.count + $0) }

        _ = try await model(TransportSpy(body: Self.answer + padding(0))).reply(to: [], tools: [])

        let model = try model(TransportSpy(body: Self.answer + padding(1)))
        await #expect(throws: ChatError.malformedReply) {
            try await model.reply(to: [], tools: [])
        }
    }

    @Test("Rejects a response that is not HTTP")
    func notHTTP() async throws {
        let model = try model(TransportSpy(status: nil, body: Self.answer))

        await #expect(throws: ChatError.malformedReply) {
            try await model.reply(to: [], tools: [])
        }
    }
}

private actor TransportSpy: HTTPTransport {
    private(set) var requests: [URLRequest] = []

    private let status: Int?
    private let body: String

    init(status: Int? = 200, body: String) {
        self.status = status
        self.body = body
    }

    func send(_ request: URLRequest) throws -> (Data, URLResponse) {
        requests.append(request)
        let url = try #require(request.url)
        let response = try status.map { status in
            try #require(HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil))
        }
        return (Data(body.utf8), response ?? URLResponse(url: url, mimeType: nil, expectedContentLength: 0, textEncodingName: nil))
    }
}

private final class AnsweringProtocol: URLProtocol {
    override static func canInit(with request: URLRequest) -> Bool {
        true
    }

    override static func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let url = request.url,
              request.value(forHTTPHeaderField: "Authorization") == nil,
              let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil) else {
            client?.urlProtocol(self, didFailWithError: URLError(.userAuthenticationRequired))
            return
        }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(ChatCompletionsModelTests.answer.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
