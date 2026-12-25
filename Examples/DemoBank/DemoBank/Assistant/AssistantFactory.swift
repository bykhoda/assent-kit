import AssentChat
import AssentKit
import FoundationModels

protocol AssistantFactory: Sendable {
    /// Returns `nil` if this kind cannot work with these settings or on this device.
    func makeAssistant(_ settings: AssistantSettings) -> (any Assistant)?
}

struct CommonAssistantFactory: AssistantFactory {
    let bank: any Bank
    let gate: AssentGate
    let channel: ApprovalChannel

    func makeAssistant(_ settings: AssistantSettings) -> (any Assistant)? {
        let context = ActionContext(gate: gate, channel: channel)
        switch settings.kind {
        case .phrases:
            return PhraseAssistant(bank: bank, context: context)
        case .apple:
            return SystemLanguageModel.default.isAvailable ? AppleAssistant(bank: bank, context: context) : nil
        case .server:
            return settings.endpoint.map { endpoint in
                ChatAssistant(
                    model: ChatCompletionsModel(endpoint: endpoint, model: settings.serverModel),
                    catalog: .bank(bank),
                    context: context,
                    instructions: AssistantInstructions.text
                )
            }
        case .hijacked:
            return HijackedAssistant(bank: bank, context: context)
        }
    }
}
