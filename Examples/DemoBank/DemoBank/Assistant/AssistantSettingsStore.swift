import Foundation

@MainActor
protocol AssistantSettingsStore: AnyObject {
    var settings: AssistantSettings { get set }
}

final class UserDefaultsAssistantSettingsStore: AssistantSettingsStore {
    private enum Key {
        static let kind = "assistant.kind"
        static let serverAddress = "assistant.server.address"
        static let serverModel = "assistant.server.model"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var settings: AssistantSettings {
        get {
            var settings = AssistantSettings()
            settings.kind = defaults.string(forKey: Key.kind).flatMap(AssistantKind.init) ?? settings.kind
            settings.serverAddress = defaults.string(forKey: Key.serverAddress) ?? settings.serverAddress
            settings.serverModel = defaults.string(forKey: Key.serverModel) ?? settings.serverModel
            return settings
        }
        set {
            defaults.set(newValue.kind.rawValue, forKey: Key.kind)
            defaults.set(newValue.serverAddress, forKey: Key.serverAddress)
            defaults.set(newValue.serverModel, forKey: Key.serverModel)
        }
    }
}
