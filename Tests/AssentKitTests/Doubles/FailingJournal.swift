import AssentKit

struct FailingJournal: Journal {
    struct Failure: Error {}

    func record(_ entry: JournalEntry) throws {
        throw Failure()
    }
}
