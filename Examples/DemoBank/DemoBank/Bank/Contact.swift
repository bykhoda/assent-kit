struct Contact: Hashable, Sendable {
    let name: String
    let account: AccountNumber
    let aliases: [String]
}
