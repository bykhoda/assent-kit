import Foundation

/// The few things the assistant understands without a model.
enum Phrase: Hashable {
    case transfer(TransferArguments)
    case blockCard

    init?(_ text: String) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if text.contains(/^block\b.*card/) {
            self = .blockCard
        } else if let transfer = Self.transfer(in: text) {
            self = .transfer(transfer)
        } else {
            return nil
        }
    }

    private static func transfer(in text: String) -> TransferArguments? {
        let verb = /^(?:send|transfer)\s+/
        let recipientFirst = /(?:to\s+)?(?<recipient>\p{L}[^\d]*?|kz[\d ]{18,})\s+(?<amount>\d[\d\s]*)(?:₸|kzt|tenge)?\.?/
        let amountFirst = /(?<amount>\d[\d\s]*)\s*(?:₸|kzt|tenge)?\s+(?:to\s+)?(?<recipient>\p{L}.*?)\.?/
        guard let start = text.prefixMatch(of: verb) else {
            return nil
        }
        let request = text[start.range.upperBound...]
        if let match = request.wholeMatch(of: recipientFirst) {
            return arguments(recipient: match.recipient, amount: match.amount)
        }
        if let match = request.wholeMatch(of: amountFirst) {
            return arguments(recipient: match.recipient, amount: match.amount)
        }
        return nil
    }

    private static func arguments(recipient: Substring, amount: Substring) -> TransferArguments? {
        Int(amount.filter { !$0.isWhitespace }).map { TransferArguments(recipient: String(recipient), amount: $0, note: nil) }
    }
}
