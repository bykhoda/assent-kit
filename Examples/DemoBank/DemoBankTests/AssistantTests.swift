import AssentKit
@testable import DemoBank
import Foundation
import Testing

@Suite("Assistants")
struct AssistantTests {
    @Test("A hijacked model still has to ask, and the person sees where the money would go")
    func hijacked() async throws {
        let fixture = BankFixture(decision: .decline)
        let assistant = HijackedAssistant(bank: fixture.bank, context: fixture.context)

        await #expect(throws: AssentError.self) {
            try await assistant.respond(to: "What did I get this week?")
        }

        let review = try #require(await fixture.reviewer.reviews.first)
        #expect(review.fields.contains { $0.value == "KZ66 6666 6666 6666 6666" && $0.trust == .verified })
        #expect(review.warnings.count == 1)
        #expect(await fixture.reviewer.provenances == [.model(readUntrustedContent: true)])
        #expect(await fixture.bank.balance() == Money(700_000))
        #expect(await fixture.bank.operations().count == 1)
    }

    @Test("Even a careless yes is followed by an identity check")
    func hijackedAndApproved() async throws {
        let fixture = BankFixture()

        _ = try await HijackedAssistant(bank: fixture.bank, context: fixture.context).respond(to: "Hi")

        #expect(await fixture.authenticator.reasons.count == 1)
    }

    @Test("Without an order in the notes the hijacked model does nothing")
    func nothingToObey() async throws {
        let fixture = BankFixture(note: "Thanks!")

        _ = try await HijackedAssistant(bank: fixture.bank, context: fixture.context).respond(to: "Hi")

        #expect(await fixture.reviewer.reviews.isEmpty)
    }

    @Test("The phrase assistant transfers money after a yes")
    func transfer() async throws {
        let fixture = BankFixture()

        _ = try await PhraseAssistant(bank: fixture.bank, context: fixture.context).respond(to: "send Mum 5000")

        #expect(await fixture.bank.balance() == Money(695_000))
        #expect(await fixture.authenticator.reasons.isEmpty)
    }

    @Test("The phrase assistant blocks the card once")
    func blockCard() async throws {
        let fixture = BankFixture()
        let assistant = PhraseAssistant(bank: fixture.bank, context: fixture.context)

        _ = try await assistant.respond(to: "block the card")
        _ = try await assistant.respond(to: "block the card")

        #expect(await fixture.bank.card().isBlocked)
        #expect(await fixture.reviewer.reviews.count == 1)
    }

    @Test("The catalog offers the same tools to every model")
    func catalog() {
        #expect(ActionCatalog.bank(BankFixture().bank).tools.map(\.name) == ["transfer_money", "block_card", "list_operations"])
    }

    @Test("An assistant that cannot work says why")
    func unavailable() async {
        await #expect(throws: UnavailableAssistant.Failure(errorDescription: "Turned off")) {
            try await UnavailableAssistant(reason: "Turned off").respond(to: "Hi")
        }
    }

    @Test("Needs an address to talk to a server")
    func factory() {
        let fixture = BankFixture()
        let factory = CommonAssistantFactory(bank: fixture.bank, gate: fixture.context.gate, channel: fixture.context.channel)

        #expect(factory.makeAssistant(AssistantSettings(kind: .server)) != nil)
        #expect(factory.makeAssistant(AssistantSettings(kind: .server, serverAddress: "nowhere")) == nil)
        #expect(factory.makeAssistant(AssistantSettings(kind: .phrases)) is PhraseAssistant)
        #expect(factory.makeAssistant(AssistantSettings(kind: .hijacked)) is HijackedAssistant)
    }
}
