import SwiftUI

/// A round picture of a person, a shop or a state.
struct Badge: View {
    enum Content: Hashable {
        case symbol(String)
        case initials(String)
    }

    let content: Content
    let color: Color

    var body: some View {
        Group {
            switch content {
            case let .symbol(name):
                Image(systemName: name)
            case let .initials(text):
                Text(verbatim: text)
            }
        }
        .font(.system(size: 17, weight: .semibold))
        .foregroundStyle(color)
        .frame(width: 44, height: 44)
        .background(color.opacity(0.16), in: .circle)
        .accessibilityHidden(true)
    }
}
