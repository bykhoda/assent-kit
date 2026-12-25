enum AssistantKind: String, CaseIterable, Identifiable, Sendable {
    /// Fixed phrases, no model at all. Works everywhere.
    case phrases
    /// The model of Apple Intelligence, on the device.
    case apple
    /// Any server with a `/chat/completions` address.
    case server
    /// Does whatever the last incoming payment tells it to.
    case hijacked

    var id: Self {
        self
    }
}
