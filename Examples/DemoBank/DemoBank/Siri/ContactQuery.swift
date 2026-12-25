import AppIntents

struct ContactQuery: EntityStringQuery {
    @Dependency private var dependencies: AppDependencies

    func entities(for identifiers: [ContactEntity.ID]) async throws -> [ContactEntity] {
        try await suggestedEntities().filter { identifiers.contains($0.id) }
    }

    func entities(matching string: String) async throws -> [ContactEntity] {
        ContactBook(contacts: try await dependencies.bank.contacts()).contacts(matching: string).map(ContactEntity.init)
    }

    func suggestedEntities() async throws -> [ContactEntity] {
        try await dependencies.bank.contacts().map(ContactEntity.init)
    }
}
