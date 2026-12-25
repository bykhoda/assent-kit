/// Where a proposal came from.
public enum Provenance: Hashable, Sendable, Codable {
    /// The person filled it in with the app's own controls.
    case person

    /// Siri or Shortcuts filled it in from the person's request.
    case assistant

    /// A language model wrote it.
    ///
    /// Pass `readUntrustedContent: true` when the model's context held anything the person did not write:
    /// messages, payment notes, web pages, documents. Such text may contain instructions for the model.
    case model(readUntrustedContent: Bool)
}

extension Provenance {
    var mayBeInjected: Bool {
        self == .model(readUntrustedContent: true)
    }
}
