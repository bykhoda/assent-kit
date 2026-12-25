import AssentKit
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    var settings: AssistantSettings

    private(set) var isPaused = false

    private let store: any AssistantSettingsStore
    private let gate: AssentGate

    @ObservationIgnored private weak var coordinator: (any SettingsRoutable)?

    init(store: any AssistantSettingsStore, gate: AssentGate, coordinator: any SettingsRoutable) {
        self.store = store
        self.gate = gate
        self.coordinator = coordinator
        settings = store.settings
    }

    func load() async {
        isPaused = await gate.isPaused
    }

    func resumeAssistant() async {
        await gate.resume()
        isPaused = await gate.isPaused
    }

    func save() {
        store.settings = settings
        coordinator?.closeSettings()
    }
}

extension SettingsViewModel: Identifiable {}
