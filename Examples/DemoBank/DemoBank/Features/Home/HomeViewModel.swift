import AssentKit
import Observation

@MainActor
@Observable
final class HomeViewModel {
    var errorMessage: String?

    private(set) var balance: Money?
    private(set) var card: PaymentCard?
    private(set) var operations: [BankOperation] = []

    private let bank: any Bank
    private let cardBlocker: any CardBlocker

    @ObservationIgnored private weak var coordinator: (any HomeRoutable)?

    init(bank: any Bank, cardBlocker: any CardBlocker, coordinator: any HomeRoutable) {
        self.bank = bank
        self.cardBlocker = cardBlocker
        self.coordinator = coordinator
    }

    var canBlockCard: Bool {
        card?.isBlocked == false
    }

    func load() async {
        do {
            balance = try await bank.balance()
            card = try await bank.card()
            operations = try await bank.operations()
        } catch {
            errorMessage = "The account could not be loaded."
        }
    }

    func blockCard() async {
        do {
            try await cardBlocker.blockCard()
        } catch let error as AssentError {
            errorMessage = error.reason == .declined ? nil : error.text
        } catch {
            errorMessage = "The card could not be blocked."
        }
        await load()
    }

    func startTransfer() {
        coordinator?.openAssistant(draft: "Send Mum ")
    }

    func openAssistant() {
        coordinator?.openAssistant(draft: "")
    }

    func openSettings() {
        coordinator?.openSettings()
    }
}
