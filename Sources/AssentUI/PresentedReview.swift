#if canImport(SwiftUI)
import AssentKit
import Foundation

public struct PresentedReview: Identifiable, Sendable {
    public let id = UUID()
    public let review: Review
    public let provenance: Provenance
}
#endif
