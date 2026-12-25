import AppIntents

struct ContactEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Contact"
    static let defaultQuery = ContactQuery()

    let id: String
    let name: String
    let aliases: [String]

    init(_ contact: Contact) {
        id = contact.account.value
        name = contact.name
        aliases = contact.aliases
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", synonyms: aliases.map { "\($0)" })
    }
}
