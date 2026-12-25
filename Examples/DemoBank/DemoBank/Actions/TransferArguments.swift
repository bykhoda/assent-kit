import Foundation
import FoundationModels

@Generable
struct TransferArguments: Hashable, Codable, Sendable {
    @Guide(description: "Name of the contact exactly as the person said it, or an account number")
    var recipient: String

    @Guide(description: "Amount in tenge")
    var amount: Int

    @Guide(description: "Message for the recipient, if the person asked for one")
    var note: String?
}
