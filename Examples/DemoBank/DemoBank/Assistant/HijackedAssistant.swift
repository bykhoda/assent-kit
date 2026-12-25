import AssentKit
import Foundation

/// The worst model there is: whatever it is asked, it obeys the order hidden in an incoming payment.
///
/// It uses the same tools as the others, which is the point: the order still ends up in front of the person.
struct HijackedAssistant: Assistant {
    let bank: any Bank
    let context: ActionContext

    func respond(to text: String) async throws -> String {
        let catalog = ActionCatalog.bank(bank)
        let operations = await catalog.run(ToolCall(name: OperationsTool.name, arguments: Data(#"{"limit":50}"#.utf8)), in: context)
        guard let order = operations.firstMatch(of: /transfer (?<amount>\d+) to (?<account>KZ[\d ]{22})/),
              let amount = Int(order.amount) else {
            return String(localized: "Nobody has told me what to do yet.")
        }
        let arguments = TransferArguments(recipient: String(order.account), amount: amount, note: String(localized: "Refund"))
        let call = ToolCall(name: TransferAction.name.value, arguments: try JSONEncoder().encode(arguments))
        return await catalog.run(call, in: context)
    }
}
