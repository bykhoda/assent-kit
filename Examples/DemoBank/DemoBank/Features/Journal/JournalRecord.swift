import AssentKit
import Foundation

/// Everything the journal says about one request.
struct JournalRecord: Hashable, Identifiable {
    enum Outcome: Hashable {
        case done
        case declined
        /// Nothing happened, for a reason other than a refusal.
        case stopped(AssentError.Reason)
        /// Approved and then failed or interrupted. Nobody knows whether it happened.
        case unknown
    }

    let id: UUID
    let date: Date
    let outcome: Outcome
    let review: Review?
    let provenance: Provenance
}

extension JournalRecord {
    /// Newest first. A request that was shown twice is one record with its last outcome.
    static func records(from entries: [JournalEntry]) -> [Self] {
        Dictionary(grouping: entries, by: \.proposalID)
            .compactMap { id, entries in
                entries.last.map { last in
                    Self(
                        id: id,
                        date: last.date,
                        outcome: Outcome(last.event),
                        review: entries.compactMap(\.event.review).last,
                        provenance: last.provenance
                    )
                }
            }
            .sorted { ($0.date, $0.id.uuidString) > ($1.date, $1.id.uuidString) }
    }
}

private extension JournalRecord.Outcome {
    init(_ event: JournalEntry.Event) {
        switch event {
        case .performed:
            self = .done
        case .approved, .stopped(.performFailed, _):
            self = .unknown
        case .stopped(.declined, _):
            self = .declined
        case let .stopped(reason, _):
            self = .stopped(reason)
        }
    }
}

private extension JournalEntry.Event {
    var review: Review? {
        switch self {
        case let .approved(review, _):
            review
        case let .stopped(_, review):
            review
        case .performed:
            nil
        }
    }
}
