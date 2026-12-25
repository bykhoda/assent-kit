import FoundationModels

@Generable
struct BlockCardArguments: Hashable, Codable, Sendable {
    @Guide(description: "Last four digits of the card, if the person named them")
    var lastDigits: String?
}
