#if canImport(FoundationModels)
import AssentKit
import FoundationModels

/// Lets a Foundation Models session propose an action.
///
/// The call waits for the person. If they decline, the model is told so and the conversation goes on: unlike an
/// error thrown from `onToolCall`, a refusal does not end the response.
@available(iOS 26, macOS 26, visionOS 26, *)
public struct AssentTool<Action: GuardedAction>: Tool where Action.Arguments: Generable {
    public let name: String
    public let description: String

    private let action: Action
    private let context: ActionContext
    private let report: @Sendable (Action.Receipt) -> String

    public init(
        _ action: Action,
        description: String,
        context: ActionContext,
        report: @escaping @Sendable (Action.Receipt) -> String
    ) {
        name = action.name.value
        self.description = description
        self.action = action
        self.context = context
        self.report = report
    }

    public func call(arguments: Action.Arguments) async throws -> String {
        let proposal = await Proposal(arguments, provenance: context.tracker.provenance)
        do throws(AssentError) {
            return report(try await context.gate.run(action, proposal: proposal, through: context.channel))
        } catch {
            return error.explanationForModel
        }
    }
}
#endif
