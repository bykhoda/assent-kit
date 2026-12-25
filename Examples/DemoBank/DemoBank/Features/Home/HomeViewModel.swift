import Observation

@MainActor
@Observable
final class HomeViewModel {
    private(set) var balance: Money?
    private(set) var card: PaymentCard?
    private(set) var operations: [BankOperation] = []
    private(set) var hasFailed = false

    private let bank: any Bank

    init(bank: any Bank) {
        self.bank = bank
    }

    func load() async {
        do {
            balance = try await bank.balance()
            card = try await bank.card()
            operations = try await bank.operations()
            hasFailed = false
        } catch {
            hasFailed = true
        }
    }
}
