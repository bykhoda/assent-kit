@testable import DemoBank
import Testing

@Suite("Phrases")
struct PhraseTests {
    @Test("Understands a transfer in both languages", arguments: [
        ("send Mum 5000", "mum", 5_000),
        ("Send to Asel 1 500 tenge", "asel", 1_500),
        ("transfer 5000 to Mum", "mum", 5_000),
        ("переведи маме 5000", "маме", 5_000),
        ("Переведи маме 5 000 ₸.", "маме", 5_000),
        ("отправь 300 тенге Руслану", "руслану", 300),
        ("send KZ22 2222 2222 2222 2222 700", "kz22 2222 2222 2222 2222", 700),
    ])
    func transfer(text: String, recipient: String, amount: Int) {
        #expect(Phrase(text) == .transfer(TransferArguments(recipient: recipient, amount: amount, note: nil)))
    }

    @Test("Understands blocking a card", arguments: ["block my card", "Block the card", "Заблокируй карту"])
    func blockCard(text: String) {
        #expect(Phrase(text) == .blockCard)
    }

    @Test("Leaves the rest alone", arguments: [
        "", "send", "send Mum", "5000", "hello", "переведи текст", "do not block the card",
    ])
    func unknown(text: String) {
        #expect(Phrase(text) == nil)
    }
}
