import AssentKit
import Observation

@MainActor
@Observable
final class JournalViewModel {
    private(set) var entries: [JournalEntry] = []
    private(set) var hasFailed = false

    private let journal: FileJournal

    init(journal: FileJournal) {
        self.journal = journal
    }

    func load() async {
        do {
            entries = try await journal.entries().reversed()
            hasFailed = false
        } catch {
            hasFailed = true
        }
    }
}
