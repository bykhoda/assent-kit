import AssentFoundationModels
import AssentKit
import Foundation
import FoundationModels
import OSLog

struct AppleAssistant: Assistant {
    private static let logger = Logger(subsystem: "io.github.bykhoda.DemoBank", category: "AppleAssistant")

    private let session: LanguageModelSession

    init(bank: any Bank, context: ActionContext) {
        session = LanguageModelSession(
            tools: [
                UntrustedOutputTool(OperationsTool(bank: bank), tracker: context.tracker),
                AssentTool(TransferAction(bank: bank), description: ToolDescriptions.transfer, context: context, report: \.text),
                AssentTool(BlockCardAction(bank: bank), description: ToolDescriptions.blockCard, context: context) { $0 },
            ],
            instructions: "The person's locale is \(Locale.current.identifier).\n" + AssistantInstructions.text
        )
    }

    func respond(to text: String) async throws -> String {
        do {
            return try await session.respond(to: text).content
        } catch {
            Self.logger.error("\(String(reflecting: error), privacy: .public)")
            throw AppleAssistantError(underlying: error)
        }
    }
}
