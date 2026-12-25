import Foundation

struct Money: Hashable, Codable, Sendable {
    let amount: Decimal

    init(_ amount: Decimal) {
        self.amount = amount
    }

    var text: String {
        amount.formatted(.currency(code: "KZT").presentation(.narrow).precision(.fractionLength(0...2)))
    }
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
