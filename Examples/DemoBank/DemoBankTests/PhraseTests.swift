@testable import DemoBank
import Testing

@Suite("Phrases")
struct PhraseTests {
    @Test("Understands a transfer in either order", arguments: [
        ("send Mum 5000", "mum", 5_000),
        ("Send to Asel 1 500 tenge", "asel", 1_500),
        ("transfer 5000 to Mum", "mum", 5_000),
        ("Send Mum 5 000 ₸.", "mum", 5_000),
        ("send 300 tenge to Ruslan", "ruslan", 300),
        ("send KZ22 2222 2222 2222 2222 700", "kz22 2222 2222 2222 2222", 700),
    ])
    func transfer(text: String, recipient: String, amount: Int) {
        #expect(Phrase(text) == .transfer(TransferArguments(recipient: recipient, amount: amount, note: nil)))
    }

    @Test("Understands blocking a card", arguments: ["block my card", "Block the card", "block card 4242"])
    func blockCard(text: String) {
        #expect(Phrase(text) == .blockCard)
    }

    @Test("Leaves the rest alone", arguments: [
        "", "send", "send Mum", "5000", "hello", "transfer the text", "do not block the card",
    ])
    func unknown(text: String) {
        #expect(Phrase(text) == nil)
    }
}
