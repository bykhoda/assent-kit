import SwiftUI

struct BalanceHeader: View {
    let balance: Money?
    let card: PaymentCard?

    var body: some View {
        VStack(spacing: 12) {
            Text(balance?.balanceText ?? AttributedString(" "))
                .font(.system(size: 50, weight: .semibold))
                .kerning(-1.5)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .contentTransition(.numericText())
                .accessibilityIdentifier("home.balance")
            if let card {
                Label {
                    Text(verbatim: "Card •• \(card.lastDigits)")
                } icon: {
                    Image(systemName: card.isBlocked ? "lock.fill" : "creditcard")
                }
                .font(.footnote.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(.background.opacity(0.7), in: .capsule)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

private extension Money {
    /// The part after the decimal point is there but does not compete for attention.
    var balanceText: AttributedString {
        var text = attributedText
        for run in text.runs where run.numberPart == .fraction || run.numberSymbol == .decimalSeparator {
            text[run.range].foregroundColor = .secondary
        }
        return text
    }
}
