import Foundation

/// Stands in for an assistant that cannot work here and says why.
struct UnavailableAssistant: Assistant {
    struct Failure: LocalizedError, Hashable {
        let errorDescription: String?
    }

    let reason: String

    func respond(to text: String) async throws -> String {
        throw Failure(errorDescription: reason)
    }
}
