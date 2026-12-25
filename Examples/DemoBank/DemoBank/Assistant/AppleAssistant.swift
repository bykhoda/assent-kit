import AssentFoundationModels
import AssentKit
import FoundationModels

struct AppleAssistant: Assistant {
    private let session: LanguageModelSession

    init(bank: any Bank, context: ActionContext) {
        session = LanguageModelSession(
            tools: [
                UntrustedOutputTool(OperationsTool(bank: bank), tracker: context.tracker),
                AssentTool(TransferAction(bank: bank), description: ToolDescriptions.transfer, context: context, report: \.text),
                AssentTool(BlockCardAction(bank: bank), description: ToolDescriptions.blockCard, context: context) { $0 },
            ],
            instructions: AssistantInstructions.text
        )
    }

    func respond(to text: String) async throws -> String {
        try await session.respond(to: text).content
    }
}
