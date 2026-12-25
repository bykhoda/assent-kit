import AssentKit
@testable import DemoBank
import Foundation
import Testing

@Suite("Journal records")
struct JournalRecordTests {
    private let review = Review(title: "Transfer to Mum?", headline: "5000")

    private func entry(_ id: UUID, at time: TimeInterval, _ event: JournalEntry.Event) -> JournalEntry {
        JournalEntry(
            proposalID: id,
            action: "transfer_money",
            provenance: .assistant,
            date: Date(timeIntervalSince1970: time),
            event: event
        )
    }

    @Test("Joins what was approved with how it ended, newest first")
    func grouping() {
        let first = UUID()
        let second = UUID()

        let records = JournalRecord.records(from: [
            entry(first, at: 1, .approved(review, authenticated: true)),
            entry(first, at: 2, .performed),
            entry(second, at: 3, .stopped(.declined, review)),
        ])

        #expect(records.map(\.id) == [second, first])
        #expect(records.map(\.outcome) == [.declined, .done])
        #expect(records.allSatisfy { $0.review == review })
    }

    @Test("Does not claim to know what it cannot know")
    func outcomes() {
        let outcome = { (event: JournalEntry.Event) in
            JournalRecord.records(from: [entry(UUID(), at: 0, event)]).first?.outcome
        }

        #expect(outcome(.approved(review, authenticated: false)) == .unknown)
        #expect(outcome(.stopped(.performFailed, nil)) == .unknown)
        #expect(outcome(.stopped(.expired, review)) == .stopped(.expired))
        #expect(JournalRecord.records(from: []).isEmpty)
    }
}
