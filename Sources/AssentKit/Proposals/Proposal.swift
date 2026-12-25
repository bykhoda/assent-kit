import Foundation

/// A request to do something, not yet checked by anyone.
public struct Proposal<Arguments: Sendable>: Identifiable, Sendable {
    public let id: UUID
    public let arguments: Arguments
    public let provenance: Provenance

    /// Reuse the `id` when the same request may be delivered twice: a proposal is approved at most once.
    public init(_ arguments: Arguments, provenance: Provenance, id: UUID = UUID()) {
        self.id = id
        self.arguments = arguments
        self.provenance = provenance
    }
}
