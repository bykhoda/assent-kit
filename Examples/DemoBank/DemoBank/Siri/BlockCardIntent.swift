import AppIntents
import AssentAppIntents
import AssentKit

struct BlockCardIntent: AppIntent {
    static let title: LocalizedStringResource = "Block the Card"
    static let description = IntentDescription("Stops payments by your card.")
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @Dependency private var dependencies: AppDependencies

    func perform() async throws -> some IntentResult & ProvidesDialog {
        do {
            let text = try await dependencies.gate.run(
                BlockCardAction(bank: dependencies.bank),
                proposal: Proposal(BlockCardArguments(lastDigits: nil), provenance: .assistant),
                through: .intent(self)
            )
            return .result(dialog: "\(text)")
        } catch {
            throw IntentFailure(error: error)
        }
    }
}
