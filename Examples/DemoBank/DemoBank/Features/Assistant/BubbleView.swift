import SwiftUI

struct BubbleView: View {
    let bubble: ChatBubble

    private var isPerson: Bool {
        bubble.author == .person
    }

    var body: some View {
        Text(verbatim: bubble.text)
            .foregroundStyle(isPerson ? Color(uiColor: .systemBackground) : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                isPerson ? Color.primary : Color(uiColor: .secondarySystemGroupedBackground),
                in: .rect(cornerRadius: 22)
            )
            .frame(maxWidth: 300, alignment: isPerson ? .trailing : .leading)
            .frame(maxWidth: .infinity, alignment: isPerson ? .trailing : .leading)
            .accessibilityIdentifier(isPerson ? "bubble.person" : "bubble.assistant")
    }
}
