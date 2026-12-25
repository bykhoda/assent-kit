enum DemoContacts {
    static let all: [Contact] = [
        contact(String(localized: "Mum"), "KZ11 1111 1111 1111 1111", ["mum", "mom", "mother", "мама", "маме", "маму"]),
        contact(String(localized: "Asel"), "KZ22 2222 2222 2222 2222", ["asel", "асель", "асели"]),
        contact(String(localized: "Ruslan"), "KZ33 3333 3333 3333 3333", ["ruslan", "руслан", "руслану"]),
    ].compactMap(\.self)

    private static func contact(_ name: String, _ account: String, _ aliases: [String]) -> Contact? {
        AccountNumber(account).map { Contact(name: name, account: $0, aliases: aliases) }
    }
}
