@testable import DemoBank
import Testing

@Suite("Contact book")
struct ContactBookTests {
    private func contact(_ name: String, _ account: String, _ aliases: [String] = []) throws -> Contact {
        Contact(name: name, account: try #require(AccountNumber(account)), aliases: aliases)
    }

    @Test("Finds a contact by name or alias, whatever the case")
    func matching() throws {
        let mum = try contact("Mum", "KZ111111111111111111", ["mother"])
        let book = ContactBook(contacts: [mum])

        #expect(book.contact(matching: " MOTHER ") == mum)
        #expect(book.contact(matching: "mum") == mum)
        #expect(book.contact(matching: "mu") == nil)
        #expect(book.contact(with: mum.account) == mum)
    }

    @Test("Does not guess between two people with the same name")
    func ambiguous() throws {
        let book = ContactBook(contacts: [
            try contact("Asel", "KZ111111111111111111"),
            try contact("Asel", "KZ222222222222222222"),
        ])

        #expect(book.contact(matching: "Asel") == nil)
        #expect(book.contacts(matching: "Asel").count == 2)
    }

    @Test("Accepts only complete account numbers", arguments: [
        ("kz11 1111 1111 1111 1111", "KZ11 1111 1111 1111 1111"),
        ("KZ1111111111111111111", nil),
        ("KZ11111111111111111", nil),
        ("RU111111111111111111", nil),
        ("", nil),
    ])
    func accountNumber(text: String, formatted: String?) {
        #expect(AccountNumber(text)?.text == formatted)
    }
}
