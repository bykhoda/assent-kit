import AssentKit
import Foundation
import Testing

@Suite("File journal")
struct FileJournalTests {
    private let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID()).jsonl")

    private func entry(_ event: JournalEntry.Event) -> JournalEntry {
        JournalEntry(
            proposalID: UUID(),
            action: "transfer",
            provenance: .model(readUntrustedContent: true),
            date: Date(timeIntervalSince1970: 1_700_000_000.25),
            event: event
        )
    }

    private var entries: [JournalEntry] {
        let review = Review(
            title: "Transfer\nnow",
            fields: [ReviewField("Кому", "Мама"), ReviewField("Note", "a/b", trust: .unverified)],
            warnings: ["New"],
            approveLabel: "Send"
        )
        return [
            entry(.approved(review, authenticated: true)),
            entry(.performed),
            entry(.stopped(.declined, review)),
            entry(.stopped(.planningFailed, nil)),
        ]
    }

    @Test("Is empty before the first entry")
    func empty() async throws {
        #expect(try await FileJournal(url: url).entries().isEmpty)
        #expect(!FileManager.default.fileExists(atPath: url.path))
    }

    @Test("Keeps every entry, one per line, for the next launch")
    func persistence() async throws {
        defer { try? FileManager.default.removeItem(at: url) }
        let entries = entries
        try await FileJournal(url: url).record(entries[0])

        let journal = FileJournal(url: url)
        for entry in entries.dropFirst() {
            try await journal.record(entry)
        }

        #expect(try await journal.entries() == entries)
        let text = try String(contentsOf: url, encoding: .utf8)
        #expect(text.split(separator: "\n", omittingEmptySubsequences: false).count == entries.count + 1)
        #expect(text.hasPrefix(#"{"action":"transfer","date":1700000000250,"event":"#))
        #expect(text.contains("a/b"))
    }

    @Test("Loses only the line a crash cut short")
    func tornLine() async throws {
        defer { try? FileManager.default.removeItem(at: url) }
        let entries = entries
        let journal = FileJournal(url: url)
        try await journal.record(entries[0])
        let intact = try Data(contentsOf: url)
        try (intact + intact.prefix(40)).write(to: url)

        try await journal.record(entries[1])

        #expect(try await journal.entries() == [entries[0], entries[1]])
    }

    @Test("Fails loudly when the file cannot be written")
    func unwritable() async {
        let journal = FileJournal(url: url.appendingPathComponent("missing/journal.jsonl"))

        await #expect(throws: (any Error).self) {
            try await journal.record(entries[0])
        }
    }
}
