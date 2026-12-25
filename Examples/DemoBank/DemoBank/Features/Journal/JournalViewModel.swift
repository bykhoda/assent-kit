import AssentKit
import Observation

@MainActor
@Observable
final class JournalViewModel {
    private(set) var records: [JournalRecord] = []
    private(set) var hasFailed = false

    private let journal: FileJournal

    init(journal: FileJournal) {
        self.journal = journal
    }

    func load() async {
        do {
            records = JournalRecord.records(from: try await journal.entries())
            hasFailed = false
        } catch {
            hasFailed = true
        }
    }
}
