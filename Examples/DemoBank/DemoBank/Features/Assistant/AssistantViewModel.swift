import AssentKit
import Foundation
import Observation

@MainActor
@Observable
final class AssistantViewModel {
    private static let noAnswer = "The assistant did not answer. Try again."

    var draft = ""

    private(set) var bubbles: [ChatBubble] = []
    private(set) var isResponding = false
    private(set) var kind: AssistantKind

    @ObservationIgnored private var assistant: (any Assistant)?
    @ObservationIgnored private weak var coordinator: (any AssistantRoutable)?

    private let factory: any AssistantFactory
    private let settings: any AssistantSettingsStore

    init(factory: any AssistantFactory, settings: any AssistantSettingsStore, coordinator: any AssistantRoutable) {
        self.factory = factory
        self.settings = settings
        self.coordinator = coordinator
        kind = settings.settings.kind
        assistant = factory.makeAssistant(settings.settings)
    }

    var suggestions: [Suggestion] {
        Suggestion.all(for: kind)
    }

    var canSend: Bool {
        !isResponding && !draft.allSatisfy(\.isWhitespace)
    }

    func send() async {
        guard canSend else {
            return
        }
        let text = draft
        draft = ""
        await ask(text)
    }

    func choose(_ suggestion: Suggestion) async {
        switch suggestion.action {
        case .ask:
            await ask(suggestion.title)
        case let .use(kind):
            settings.settings.kind = kind
            startOver()
        }
    }

    func ask(_ text: String) async {
        guard !isResponding else {
            return
        }
        isResponding = true
        defer { isResponding = false }
        bubbles.append(ChatBubble(author: .person, text: text))
        bubbles.append(ChatBubble(author: .assistant, text: await answer(to: text)))
    }

    /// Begins a new conversation with the assistant chosen in the settings.
    func startOver() {
        kind = settings.settings.kind
        assistant = factory.makeAssistant(settings.settings)
        bubbles = []
    }

    func openSettings() {
        coordinator?.openSettings()
    }

    private func answer(to text: String) async -> String {
        guard let assistant else {
            return "The address of the server is not complete. Check it in the settings above."
        }
        do {
            return try await assistant.respond(to: text)
        } catch let error as AssentError {
            return error.text
        } catch let error as LocalizedError {
            return error.errorDescription ?? Self.noAnswer
        } catch {
            return Self.noAnswer
        }
    }
}
