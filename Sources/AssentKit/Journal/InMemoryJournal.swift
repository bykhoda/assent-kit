/// A journal that is lost when the app quits. Meant for previews, tests and prototypes.
public actor InMemoryJournal: Journal {
    public private(set) var entries: [JournalEntry] = []

    public init() {}

    public func record(_ entry: JournalEntry) {
        entries.append(entry)
    }
}
