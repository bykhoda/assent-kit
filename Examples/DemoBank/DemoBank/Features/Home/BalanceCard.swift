import SwiftUI

struct BalanceCard: View {
    let balance: Money
    let card: PaymentCard?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Balance")
                .font(.subheadline)
                .opacity(0.8)
            Text(verbatim: balance.text)
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .contentTransition(.numericText())
                .accessibilityIdentifier("home.balance")
            if let card {
                HStack {
                    Text(verbatim: "•• \(card.lastDigits)")
                        .monospacedDigit()
                    Spacer()
                    if card.isBlocked {
                        Label("Blocked", systemImage: "lock.fill")
                    }
                }
                .font(.subheadline.weight(.medium))
                .padding(.top, 24)
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.accentColor.gradient, in: .rect(cornerRadius: 22))
        .accessibilityElement(children: .combine)
    }
}
