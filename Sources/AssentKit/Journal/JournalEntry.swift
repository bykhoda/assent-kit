import Foundation

public struct JournalEntry: Hashable, Sendable, Codable {
    public enum Event: Hashable, Sendable, Codable {
        /// The person approved this review.
        ///
        /// If no `performed` or `stopped` entry follows, the app was interrupted and the outcome is unknown.
        case approved(Review, authenticated: Bool)
        case performed
        case stopped(AssentError.Reason, Review?)
    }

    public let proposalID: UUID
    public let action: ActionName
    public let provenance: Provenance
    public let date: Date
    public let event: Event

    public init(proposalID: UUID, action: ActionName, provenance: Provenance, date: Date, event: Event) {
        self.proposalID = proposalID
        self.action = action
        self.provenance = provenance
        self.date = date
        self.event = event
    }
}
