import AssentKit
import AssentLocalAuthentication

@MainActor
struct CommonModuleFactory {
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    private var channel: ApprovalChannel {
        ApprovalChannel(reviewer: dependencies.presenter, authenticator: DeviceOwnerAuthenticator())
    }
}

extension CommonModuleFactory: ModuleFactory {
    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(bank: dependencies.bank)
    }

    func makeAssistantViewModel(coordinator: any AssistantRoutable) -> AssistantViewModel {
        AssistantViewModel(
            factory: CommonAssistantFactory(bank: dependencies.bank, gate: dependencies.gate, channel: channel),
            settings: dependencies.settings,
            coordinator: coordinator
        )
    }

    func makeJournalViewModel() -> JournalViewModel {
        JournalViewModel(journal: dependencies.journal)
    }

    func makeSettingsViewModel(coordinator: any SettingsRoutable) -> SettingsViewModel {
        SettingsViewModel(store: dependencies.settings, gate: dependencies.gate, coordinator: coordinator)
    }
}
