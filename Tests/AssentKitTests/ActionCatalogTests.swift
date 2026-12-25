@testable import AssentKit
import AssentTesting
import Foundation
import Testing

@Suite("Catalog")
struct ActionCatalogTests {
    private struct Query: Decodable {
        let month: Int
    }

    private struct ReadFailure: Error {}

    private let bench = Bench()
    private let action = TransferAction()

    private var context: ActionContext {
        ActionContext(gate: bench.gate, channel: bench.channel)
    }

    private var catalog: ActionCatalog {
        var catalog = ActionCatalog()
        catalog.add(action, description: "Sends money", parameters: .object([])) { "Sent \($0.plan.amount)" }
        catalog.addReader(ToolDefinition(name: "history", description: "Reads history", parameters: .object([]))) { (query: Query) in
            guard query.month > 0 else {
                throw ReadFailure()
            }
            return "Month \(query.month)"
        }
        return catalog
    }

    private func call(_ name: String, _ arguments: String) -> ToolCall {
        ToolCall(name: name, arguments: Data(arguments.utf8))
    }

    @Test("Describes its tools in the order they were added")
    func tools() {
        #expect(catalog.tools.map(\.name) == ["transfer", "history"])
        #expect(catalog.tools.first == ToolDefinition(name: "transfer", description: "Sends money", parameters: .object([])))
    }

    @Test("Runs an approved action and reports it")
    func approved() async {
        let report = await catalog.run(call("transfer", #"{"recipient":"Mum","amount":5000}"#), in: context)

        #expect(report == "Sent 5000")
        #expect(await action.ledger.receipts.count == 1)
        #expect(await bench.journal.entries.first?.provenance == .model(readUntrustedContent: false))
    }

    @Test("Tells the model about a refusal")
    func declined() async {
        let bench = Bench(reviewer: ReviewerSpy(.decline))
        let context = ActionContext(gate: bench.gate, channel: bench.channel)

        let report = await catalog.run(call("transfer", #"{"recipient":"Mum","amount":5000}"#), in: context)

        #expect(report == AssentError(.declined).explanationForModel)
    }

    @Test("Everything read by a tool counts as untrusted for the rest of the conversation")
    func readerTaintsContext() async {
        let context = context

        #expect(await catalog.run(call("history", #"{"month":3}"#), in: context) == "Month 3")
        #expect(await context.tracker.hasReadUntrustedContent)

        _ = await catalog.run(call("transfer", #"{"recipient":"Mum","amount":5000}"#), in: context)
        #expect(await bench.journal.entries.first?.provenance == .model(readUntrustedContent: true))
    }

    @Test("A failed read is reported without details")
    func readerFails() async {
        #expect(await catalog.run(call("history", #"{"month":0}"#), in: context) == "The data could not be read.")
    }

    @Test("Refuses unknown tools and arguments that do not fit", arguments: [
        ("delete_everything", "{}"),
        ("transfer", "{}"),
        ("transfer", "not json"),
        ("transfer", #"{"recipient":"Mum","amount":"5000"}"#),
        ("history", "{}"),
    ])
    func refused(name: String, arguments: String) async {
        let context = context

        let report = await catalog.run(call(name, arguments), in: context)

        #expect(report.hasPrefix("Nothing was done."))
        #expect(await bench.reviewer.reviews.isEmpty)
        #expect(await !context.tracker.hasReadUntrustedContent)
    }

    @Test("Refuses oversized arguments", arguments: [(0, true), (1, false)])
    func size(excess: Int, isAccepted: Bool) async {
        let arguments = #"{"recipient":"Mum","amount":5000}"#
        let padding = String(repeating: " ", count: ActionCatalog.argumentSizeLimit - arguments.utf8.count + excess)

        let report = await catalog.run(call("transfer", arguments + padding), in: context)

        #expect((report == "Sent 5000") == isAccepted)
    }
}
