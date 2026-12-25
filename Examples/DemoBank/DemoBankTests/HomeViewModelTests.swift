import AssentKit
@testable import DemoBank
import Testing

@MainActor
@Suite("Home screen")
struct HomeViewModelTests {
    private let coordinator = HomeRoutableSpy()

    private func viewModel(_ fixture: BankFixture) -> HomeViewModel {
        let blocker = GuardedCardBlocker(bank: fixture.bank, gate: fixture.context.gate, channel: fixture.context.channel)
        return HomeViewModel(bank: fixture.bank, cardBlocker: blocker, coordinator: coordinator)
    }

    @Test("Shows the account")
    func load() async {
        let viewModel = viewModel(BankFixture())

        await viewModel.load()

        #expect(viewModel.balance == Money(700_000))
        #expect(viewModel.operations.count == 1)
        #expect(viewModel.canBlockCard)
    }

    @Test("The button asks for approval like everyone else")
    func blockCard() async {
        let fixture = BankFixture()
        let viewModel = viewModel(fixture)

        await viewModel.blockCard()

        #expect(await fixture.reviewer.provenances == [.person])
        #expect(!viewModel.canBlockCard)
        #expect(viewModel.errorMessage == nil)
    }

    @Test("Changing one's mind is not an error")
    func declined() async {
        let viewModel = viewModel(BankFixture(decision: .decline))

        await viewModel.blockCard()

        #expect(viewModel.canBlockCard)
        #expect(viewModel.errorMessage == nil)
    }

    @Test("Explains why the card was not blocked")
    func paused() async {
        let viewModel = viewModel(BankFixture(decision: .decline))

        for _ in 0...GateLimits.standard.declinesBeforePause {
            await viewModel.blockCard()
        }

        #expect(viewModel.errorMessage != nil)
    }

    @Test("Opens the other screens")
    func routing() {
        let viewModel = viewModel(BankFixture())

        viewModel.startTransfer()
        viewModel.openAssistant()
        viewModel.openSettings()

        #expect(coordinator.drafts == ["Send Mum ", ""])
        #expect(coordinator.openSettingsCount == 1)
    }
}
