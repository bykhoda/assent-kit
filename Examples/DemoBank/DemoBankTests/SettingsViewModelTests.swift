import AssentKit
@testable import DemoBank
import Foundation
import Testing

@MainActor
@Suite("Settings screen")
struct SettingsViewModelTests {
    @Test("Saves on closing")
    func save() {
        let store = AssistantSettingsStoreFake()
        let coordinator = SettingsRoutableSpy()
        let viewModel = SettingsViewModel(store: store, gate: AssentGate(journal: InMemoryJournal()), coordinator: coordinator)
        viewModel.settings.kind = .server
        #expect(store.settings.kind == .phrases)

        viewModel.save()

        #expect(store.settings.kind == .server)
        #expect(coordinator.closeSettingsCount == 1)
    }

    @Test("Lets a paused assistant ask again")
    func resume() async throws {
        let fixture = BankFixture(decision: .decline)
        let assistant = PhraseAssistant(bank: fixture.bank, context: fixture.context)
        for _ in 0..<GateLimits.standard.declinesBeforePause {
            _ = try? await assistant.respond(to: "send mum 1")
        }
        let viewModel = SettingsViewModel(
            store: AssistantSettingsStoreFake(),
            gate: fixture.context.gate,
            coordinator: SettingsRoutableSpy()
        )

        await viewModel.load()
        #expect(viewModel.isPaused)

        await viewModel.resumeAssistant()
        #expect(!viewModel.isPaused)
    }

    @Test("Remembers the settings between launches")
    func persistence() throws {
        let suite = "SettingsViewModelTests"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let settings = AssistantSettings(kind: .server, serverAddress: "https://models.example.com", serverModel: "m")

        UserDefaultsAssistantSettingsStore(defaults: defaults).settings = settings

        #expect(UserDefaultsAssistantSettingsStore(defaults: defaults).settings == settings)
    }
}
