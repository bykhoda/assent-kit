import Foundation

/// A made-up account number: "KZ" and 18 digits. Real ones have a checksum and a bank code.
struct AccountNumber: Hashable, Codable, Sendable {
    let value: String

    init?(_ text: String) {
        let compact = text.uppercased().filter { !$0.isWhitespace }
        guard compact.wholeMatch(of: /KZ[0-9]{18}/) != nil else {
            return nil
        }
        value = compact
    }

    var text: String {
        stride(from: 0, to: value.count, by: 4)
            .map { value.dropFirst($0).prefix(4) }
            .joined(separator: " ")
    }
}
