import Foundation

struct ContactBook {
    let contacts: [Contact]

    /// Finds the one contact meant by the text. Two matches are as good as none: the app does not guess.
    func contact(matching text: String) -> Contact? {
        let matches = contacts(matching: text)
        return matches.count == 1 ? matches.first : nil
    }

    func contacts(matching text: String) -> [Contact] {
        let query = Self.normalized(text)
        return contacts.filter { contact in
            ([contact.name] + contact.aliases).contains { Self.normalized($0) == query }
        }
    }

    func contact(with account: AccountNumber) -> Contact? {
        contacts.first { $0.account == account }
    }

    private static func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }
}
