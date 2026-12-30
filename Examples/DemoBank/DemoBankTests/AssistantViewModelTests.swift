import AssentKit
@testable import DemoBank
import Foundation
import Testing

@MainActor
@Suite("Assistant screen")
struct AssistantViewModelTests {
    private let coordinator = AssistantRoutableSpy()
    private let store = AssistantSettingsStoreFake()

    private func viewModel(_ assistant: AssistantStub? = AssistantStub()) -> AssistantViewModel {
        AssistantViewModel(factory: AssistantFactoryStub(assistant: assistant), settings: store, coordinator: coordinator)
    }

    @Test("Shows the question and the answer")
    func send() async {
        let viewModel = viewModel()
        viewModel.draft = "hi"

        await viewModel.send()

        #expect(viewModel.bubbles.map(\.text) == ["hi", "HI"])
        #expect(viewModel.bubbles.map(\.author) == [.person, .assistant])
        #expect(viewModel.draft.isEmpty)
        #expect(!viewModel.isResponding)
    }

    @Test("Does not send blank messages")
    func blank() async {
        let viewModel = viewModel()
        viewModel.draft = " \n"

        await viewModel.send()

        #expect(viewModel.bubbles.isEmpty)
    }

    @Test("Explains what went wrong")
    func failure() async {
        struct Failure: Error {}
        let viewModel = viewModel(AssistantStub { _ in throw Failure() })

        await viewModel.ask("hi")

        #expect(viewModel.bubbles.count == 2)
    }

    @Test("Passes on an explanation written for people")
    func explainedFailure() async {
        struct Failure: LocalizedError {
            let errorDescription: String? = "Write in English."
        }
        let viewModel = viewModel(AssistantStub { _ in throw Failure() })

        await viewModel.ask("привет")

        #expect(viewModel.bubbles.last?.text == "Write in English.")
    }

    @Test("Says so when the assistant is not available")
    func unavailable() async {
        let viewModel = viewModel(nil)

        await viewModel.ask("hi")

        #expect(viewModel.bubbles.count == 2)
    }

    @Test("Starts over with the assistant from the settings")
    func startOver() async {
        let viewModel = viewModel()
        await viewModel.ask("hi")
        store.settings.kind = .hijacked

        viewModel.startOver()

        #expect(viewModel.bubbles.isEmpty)
        #expect(viewModel.kind == .hijacked)
        #expect(viewModel.suggestions.count == 1)
    }

    @Test("A suggestion asks a question or changes the assistant")
    func suggestions() async throws {
        let viewModel = viewModel()
        let question = try #require(viewModel.suggestions.first { $0.action == .ask })
        let change = try #require(viewModel.suggestions.first { $0.action == .use(.hijacked) })

        await viewModel.choose(question)
        #expect(viewModel.bubbles.first?.text == question.title)

        await viewModel.choose(change)
        #expect(viewModel.kind == .hijacked)
        #expect(store.settings.kind == .hijacked)
        #expect(viewModel.bubbles.isEmpty)
    }

    @Test("Opens the settings through the coordinator and does not keep it alive")
    func routing() {
        viewModel().openSettings()
        #expect(coordinator.openSettingsCount == 1)

        weak var weakCoordinator: AssistantRoutableSpy?
        let viewModel: AssistantViewModel
        do {
            let coordinator = AssistantRoutableSpy()
            weakCoordinator = coordinator
            viewModel = AssistantViewModel(factory: AssistantFactoryStub(), settings: store, coordinator: coordinator)
        }
        #expect(weakCoordinator == nil)
        viewModel.openSettings()
    }
}
