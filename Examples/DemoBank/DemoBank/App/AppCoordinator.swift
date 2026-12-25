import Observation

@MainActor
@Observable
final class AppCoordinator {
    enum Tab: Hashable {
        case home
        case assistant
        case journal
    }

    var tab = Tab.home
    var settings: SettingsViewModel?

    let home: HomeViewModel
    let journal: JournalViewModel
    private(set) var assistant: AssistantViewModel?

    @ObservationIgnored private let factory: any ModuleFactory

    init(factory: any ModuleFactory) {
        self.factory = factory
        home = factory.makeHomeViewModel()
        journal = factory.makeJournalViewModel()
        assistant = factory.makeAssistantViewModel(coordinator: self)
    }
}

extension AppCoordinator: AssistantRoutable {
    func openSettings() {
        settings = factory.makeSettingsViewModel(coordinator: self)
    }
}

extension AppCoordinator: SettingsRoutable {
    func closeSettings() {
        settings = nil
        assistant?.startOver()
    }
}
