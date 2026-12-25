@MainActor
protocol ModuleFactory {
    func makeHomeViewModel(coordinator: any HomeRoutable) -> HomeViewModel
    func makeAssistantViewModel(coordinator: any AssistantRoutable) -> AssistantViewModel
    func makeJournalViewModel() -> JournalViewModel
    func makeSettingsViewModel(coordinator: any SettingsRoutable) -> SettingsViewModel
}
