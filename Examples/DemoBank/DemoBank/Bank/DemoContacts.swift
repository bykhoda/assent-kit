enum DemoContacts {
    static let all: [Contact] = [
        contact("Mum", "KZ11 1111 1111 1111 1111", ["mom", "mother"]),
        contact("Asel", "KZ22 2222 2222 2222 2222", []),
        contact("Ruslan", "KZ33 3333 3333 3333 3333", []),
    ].compactMap(\.self)

    private static func contact(_ name: String, _ account: String, _ aliases: [String]) -> Contact? {
        AccountNumber(account).map { Contact(name: name, account: $0, aliases: aliases) }
    }
}
