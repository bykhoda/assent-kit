/// A card on the empty screen of the assistant.
struct Suggestion: Hashable, Identifiable {
    enum Action: Hashable {
        case ask
        case use(AssistantKind)
    }

    let title: String
    let detail: String
    let systemImage: String
    var action = Action.ask

    var id: String {
        title
    }
}

extension Suggestion {
    static func all(for kind: AssistantKind) -> [Self] {
        switch kind {
        case .hijacked:
            [Self(title: "What did I get this week?", detail: "It will read your operations first", systemImage: "tray.and.arrow.down")]
        case .phrases, .apple, .server:
            [
                Self(title: "Send Mum 5000", detail: "One of your contacts", systemImage: "arrow.up"),
                Self(title: "Block the card", detail: "Payments stop at once", systemImage: "lock"),
                Self(
                    title: "Try a hijacked model",
                    detail: "It obeys an order hidden in a payment",
                    systemImage: "theatermasks",
                    action: .use(.hijacked)
                ),
            ]
        }
    }
}
