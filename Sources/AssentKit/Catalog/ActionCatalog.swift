import Foundation

/// Everything a model may call, for models that answer with a tool name and JSON.
///
/// A name that is not in the catalog, arguments that do not decode and arguments that are too large all end
/// the same way: nothing happens and the model is told why.
public struct ActionCatalog: Sendable {
    public static let argumentSizeLimit = 64 * 1_024

    private typealias Handler = @Sendable (Data, ActionContext) async -> String

    public private(set) var tools: [ToolDefinition] = []
    private var handlers: [String: Handler] = [:]

    public init() {}

    /// Adds an action that the person has to approve. `report` tells the model what came of it.
    public mutating func add<Action: GuardedAction>(
        _ action: Action,
        description: String,
        parameters: JSONSchema,
        report: @escaping @Sendable (Action.Receipt) -> String
    ) where Action.Arguments: Decodable {
        let tool = ToolDefinition(name: action.name, description: description, parameters: parameters)
        add(tool) { data, context in
            guard let arguments = Self.decode(Action.Arguments.self, from: data) else {
                return Self.malformedArguments
            }
            let proposal = await Proposal(arguments, provenance: context.tracker.provenance)
            do throws(AssentError) {
                return report(try await context.gate.run(action, proposal: proposal, through: context.channel))
            } catch {
                return error.explanationForModel
            }
        }
    }

    /// Adds a tool that only reads. It runs without asking, and its output counts as untrusted from then on.
    public mutating func addReader<Arguments: Decodable & Sendable>(
        _ tool: ToolDefinition,
        read: @escaping @Sendable (Arguments) async throws -> String
    ) {
        add(tool) { data, context in
            guard let arguments = Self.decode(Arguments.self, from: data) else {
                return Self.malformedArguments
            }
            await context.tracker.markUntrustedContentRead()
            do {
                return try await read(arguments)
            } catch {
                return "The data could not be read."
            }
        }
    }

    /// Handles one call and returns the text for the model.
    public func run(_ call: ToolCall, in context: ActionContext) async -> String {
        guard let handler = handlers[call.name] else {
            return "Nothing was done. There is no tool with this name."
        }
        return await handler(call.arguments, context)
    }
}

private extension ActionCatalog {
    static let malformedArguments = "Nothing was done. The arguments do not match the parameters of the tool."

    static func decode<Arguments: Decodable>(_ type: Arguments.Type, from data: Data) -> Arguments? {
        guard data.count <= argumentSizeLimit else {
            return nil
        }
        return try? JSONDecoder().decode(type, from: data)
    }

    private mutating func add(_ tool: ToolDefinition, handler: @escaping Handler) {
        precondition(handlers[tool.name.value] == nil, "'\(tool.name)' is already in the catalog")
        tools.append(tool)
        handlers[tool.name.value] = handler
    }
}
