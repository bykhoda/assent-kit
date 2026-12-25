import AppIntents
import AssentAppIntents
import AssentKit

struct TransferIntent: AppIntent {
    static let title: LocalizedStringResource = "Transfer Money"
    static let description = IntentDescription("Sends money to one of your contacts.")
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresLocalDeviceAuthentication

    static var parameterSummary: some ParameterSummary {
        Summary("Send \(\.$amount) tenge to \(\.$recipient)")
    }

    @Parameter(title: "Recipient")
    var recipient: ContactEntity

    @Parameter(title: "Amount", inclusiveRange: (1, 1_000_000))
    var amount: Int

    @Dependency private var dependencies: AppDependencies

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let arguments = TransferArguments(recipient: recipient.id, amount: amount, note: nil)
        do {
            let receipt = try await dependencies.gate.run(
                TransferAction(bank: dependencies.bank),
                proposal: Proposal(arguments, provenance: .assistant),
                through: .intent(self, actionName: .send)
            )
            return .result(dialog: "\(receipt.text)")
        } catch {
            throw IntentFailure(error: error)
        }
    }
}
