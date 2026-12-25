#if canImport(FoundationModels)
import AssentFoundationModels
import AssentKit
import AssentTesting
import FoundationModels
import Testing

@Suite("Foundation Models tools")
struct AssentToolTests {
    @available(iOS 26, macOS 26, visionOS 26, *)
    private func context(_ reviewer: ReviewerSpy) -> ActionContext {
        ActionContext(
            gate: AssentGate(journal: InMemoryJournal()),
            channel: ApprovalChannel(reviewer: reviewer, authenticator: AuthenticatorSpy())
        )
    }

    @available(iOS 26, macOS 26, visionOS 26, *)
    private func tool(_ reviewer: ReviewerSpy) -> AssentTool<BlockCardAction> {
        AssentTool(BlockCardAction(), description: "Blocks a card", context: context(reviewer)) { "Blocked \($0)" }
    }

    @available(iOS 26, macOS 26, visionOS 26, *)
    @Test("Is described by the action")
    func description() {
        let tool = tool(ReviewerSpy())

        #expect(tool.name == "block_card")
        #expect(tool.description == "Blocks a card")
    }

    @available(iOS 26, macOS 26, visionOS 26, *)
    @Test("Reports what was done")
    func approved() async throws {
        #expect(try await tool(ReviewerSpy()).call(arguments: BlockCardArguments(lastDigits: "4242")) == "Blocked 4242")
    }

    @available(iOS 26, macOS 26, visionOS 26, *)
    @Test("A refusal is an answer for the model, not an error")
    func declined() async throws {
        let answer = try await tool(ReviewerSpy(.decline)).call(arguments: BlockCardArguments(lastDigits: "4242"))

        #expect(answer.hasPrefix("Nothing was done."))
    }

    @available(iOS 26, macOS 26, visionOS 26, *)
    @Test("A wrapped tool behaves as before and marks the context")
    func untrustedOutput() async throws {
        let tracker = UntrustedContentTracker()
        let tool = UntrustedOutputTool(NotesTool(), tracker: tracker)

        #expect(tool.name == "notes")
        #expect(tool.description == "Reads notes")
        #expect(tool.includesSchemaInInstructions == NotesTool().includesSchemaInInstructions)
        #expect(tool.parameters.debugDescription == NotesTool().parameters.debugDescription)
        #expect(try await tool.call(arguments: BlockCardArguments(lastDigits: "1")) == "Note 1")
        #expect(await tracker.hasReadUntrustedContent)
    }
}

@available(iOS 26, macOS 26, visionOS 26, *)
@Generable
struct BlockCardArguments {
    var lastDigits: String
}

@available(iOS 26, macOS 26, visionOS 26, *)
private struct BlockCardAction: GuardedAction {
    let name: ActionName = "block_card"

    func plan(for arguments: BlockCardArguments) -> String {
        arguments.lastDigits
    }

    func review(of plan: String) -> Review {
        Review(title: "Block the card \(plan)?")
    }

    func perform(_ approval: consuming Approval<String>) -> String {
        approval.plan
    }
}

@available(iOS 26, macOS 26, visionOS 26, *)
private struct NotesTool: Tool {
    let name = "notes"
    let description = "Reads notes"

    func call(arguments: BlockCardArguments) async throws -> String {
        "Note \(arguments.lastDigits)"
    }
}
#endif
