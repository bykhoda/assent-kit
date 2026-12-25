/// Remembers that a model has read something the person did not write.
///
/// There is no way back: once untrusted text is in the context, every later proposal may be steered by it.
/// Start a new tracker together with a new conversation.
public actor UntrustedContentTracker {
    public private(set) var hasReadUntrustedContent: Bool

    public init(hasReadUntrustedContent: Bool = false) {
        self.hasReadUntrustedContent = hasReadUntrustedContent
    }

    public var provenance: Provenance {
        .model(readUntrustedContent: hasReadUntrustedContent)
    }

    public func markUntrustedContentRead() {
        hasReadUntrustedContent = true
    }
}
