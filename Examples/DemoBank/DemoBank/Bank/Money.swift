import Foundation

struct Money: Hashable, Codable, Sendable {
    let amount: Decimal

    init(_ amount: Decimal) {
        self.amount = amount
    }

    var text: String {
        amount.formatted(Self.format.precision(.fractionLength(0...2)))
    }

    /// With a sign in front of incoming money, for lists of operations.
    var changeText: String {
        amount.formatted(Self.format.precision(.fractionLength(0...2)).sign(strategy: .always()))
    }

    /// With two decimals, each part marked by the formatter.
    var attributedText: AttributedString {
        amount.formatted(Self.format.precision(.fractionLength(2)).attributed)
    }

    private static let format = Decimal.FormatStyle.Currency(code: "KZT").presentation(.narrow)
}

extension Money: Comparable {
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.amount < rhs.amount
    }
}

extension Money: AdditiveArithmetic {
    static let zero = Self(0)

    static func + (lhs: Self, rhs: Self) -> Self {
        Self(lhs.amount + rhs.amount)
    }

    static func - (lhs: Self, rhs: Self) -> Self {
        Self(lhs.amount - rhs.amount)
    }
}
