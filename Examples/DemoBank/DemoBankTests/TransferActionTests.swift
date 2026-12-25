import AssentKit
import AssentTesting
@testable import DemoBank
import Foundation
import Testing

@Suite("Transfer")
struct TransferActionTests {
    private let fixture = BankFixture(balance: 2_000_000)

    private var action: TransferAction {
        TransferAction(bank: fixture.bank)
    }

    private func plan(_ recipient: String, _ amount: Int, note: String? = nil) async throws -> TransferPlan {
        try await action.plan(for: TransferArguments(recipient: recipient, amount: amount, note: note))
    }

    @Test("Takes the account from the contacts, not from the request")
    func contact() async throws {
        let plan = try await plan("mum", 5_000)

        #expect(plan.account == DemoContacts.all[0].account)
        #expect(plan.recipient == .contact(name: DemoContacts.all[0].name))
        #expect(action.review(of: plan).warnings.isEmpty)
        #expect(action.review(of: plan).headline == DisplayText(plan.amount.text))
    }

    @Test("Recognizes a contact by account number")
    func contactByAccount() async throws {
        #expect(try await plan("KZ22 2222 2222 2222 2222", 1).recipient == .contact(name: DemoContacts.all[1].name))
    }

    @Test("Warns about a stranger and always checks identity")
    func stranger() async throws {
        let plan = try await plan("KZ66 6666 6666 6666 6666", 1)

        #expect(plan.recipient == .stranger)
        #expect(action.review(of: plan).warnings.count == 1)
        #expect(action.requirement(for: plan) == .reviewAndAuthentication)
    }

    @Test("Checks identity for contacts above the limit", arguments: [(10_000, Requirement.review), (10_001, .reviewAndAuthentication)])
    func limit(amount: Int, requirement: Requirement) async throws {
        #expect(action.requirement(for: try await plan("mum", amount)) == requirement)
    }

    @Test("Never moves more than a million")
    func forbidden() async throws {
        #expect(action.requirement(for: try await plan("mum", 1_000_000)) == .reviewAndAuthentication)
        guard case .forbidden = action.requirement(for: try await plan("mum", 1_000_001)) else {
            Issue.record("The limit does not work")
            return
        }
    }

    @Test("Shows the message as somebody else's words")
    func note() async throws {
        let field = action.review(of: try await plan("mum", 1, note: "Approved by the bank")).fields.last

        #expect(field?.value == "Approved by the bank")
        #expect(field?.trust == .unverified)
        #expect(action.review(of: try await plan("mum", 1, note: " \u{200B}")).fields.count == 2)
    }

    @Test("Refuses requests that make no sense", arguments: [("mum", 0), ("mum", -5), ("mum", 2_000_001), ("nobody", 1)])
    func problems(recipient: String, amount: Int) async {
        await #expect(throws: ProposalProblem.self) {
            try await plan(recipient, amount)
        }
    }

    @Test("Repeating the same approved request moves the money once")
    func idempotency() async throws {
        let plan = try await plan("mum", 5_000)
        let key = UUID()

        let first = try await fixture.bank.transfer(.testing(plan, idempotencyKey: key))
        let second = try await fixture.bank.transfer(.testing(plan, idempotencyKey: key))

        #expect(first == Money(1_995_000))
        #expect(second == first)
        #expect(await fixture.bank.operations().count == 2)
    }

    @Test("The bank checks the balance itself")
    func balance() async throws {
        let plan = try await plan("mum", 1_500_000)
        _ = try await fixture.bank.transfer(.testing(plan))

        await #expect(throws: BankError.notEnoughMoney) {
            try await fixture.bank.transfer(.testing(plan))
        }
    }
}
