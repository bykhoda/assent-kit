#if canImport(SwiftUI)
import AssentKit
import SwiftUI

struct ReviewButtons: View {
    let approveLabel: DisplayText?
    let needsCare: Bool
    let hasSeenEnd: Bool
    let isArmed: Bool
    let onDecision: (Decision) -> Void

    var body: some View {
        VStack(spacing: 4) {
            if !hasSeenEnd {
                Label {
                    Text("Scroll to the end to approve", bundle: .module)
                } icon: {
                    Image(systemName: "arrow.down")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.bottom, 8)
            }
            if needsCare {
                declineButton.buttonStyle(ProminentReviewButtonStyle())
                approveButton.buttonStyle(QuietReviewButtonStyle(color: .orange))
            } else {
                approveButton.buttonStyle(ProminentReviewButtonStyle())
                declineButton.buttonStyle(QuietReviewButtonStyle(color: .primary))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var approveButton: some View {
        Button {
            onDecision(.approve)
        } label: {
            approveLabel.map { Text(verbatim: $0.value) } ?? Text("Approve", bundle: .module)
        }
        .disabled(!isArmed || !hasSeenEnd)
        .accessibilityIdentifier("assent.approve")
    }

    private var declineButton: some View {
        Button {
            onDecision(.decline)
        } label: {
            Text("Don’t allow", bundle: .module)
        }
        .accessibilityIdentifier("assent.decline")
    }
}
#endif
