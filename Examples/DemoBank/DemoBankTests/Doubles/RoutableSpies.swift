@testable import DemoBank

@MainActor
final class AssistantRoutableSpy: AssistantRoutable {
    private(set) var openSettingsCount = 0

    func openSettings() {
        openSettingsCount += 1
    }
}

@MainActor
final class SettingsRoutableSpy: SettingsRoutable {
    private(set) var closeSettingsCount = 0

    func closeSettings() {
        closeSettingsCount += 1
    }
}
