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

    @ObservationIgnored private(set) lazy var home = factory.makeHomeViewModel(coordinator: self)
    @ObservationIgnored private(set) lazy var assistant = factory.makeAssistantViewModel(coordinator: self)
    @ObservationIgnored private(set) lazy var journal = factory.makeJournalViewModel()

    @ObservationIgnored private let factory: any ModuleFactory

    init(factory: any ModuleFactory) {
        self.factory = factory
    }

    func openSettings() {
        settings = factory.makeSettingsViewModel(coordinator: self)
    }
}

extension AppCoordinator: HomeRoutable {
    func openAssistant(draft: String) {
        assistant.draft = draft
        tab = .assistant
    }
}

extension AppCoordinator: AssistantRoutable {}

extension AppCoordinator: SettingsRoutable {
    func closeSettings() {
        settings = nil
        assistant.startOver()
    }
}
