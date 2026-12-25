import SwiftUI

struct BubbleView: View {
    let bubble: ChatBubble

    private var isPerson: Bool {
        bubble.author == .person
    }

    var body: some View {
        Text(verbatim: bubble.text)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .foregroundStyle(isPerson ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
            .background(isPerson ? AnyShapeStyle(.tint) : AnyShapeStyle(.fill.tertiary), in: .rect(cornerRadius: 20))
            .frame(maxWidth: .infinity, alignment: isPerson ? .trailing : .leading)
            .accessibilityIdentifier(isPerson ? "bubble.person" : "bubble.assistant")
    }
}
