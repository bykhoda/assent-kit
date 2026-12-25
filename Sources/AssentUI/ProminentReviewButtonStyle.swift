#if canImport(SwiftUI)
import SwiftUI

struct ProminentReviewButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        ProminentReviewButton(label: configuration.label, isPressed: configuration.isPressed)
    }
}

private struct ProminentReviewButton<Label: View>: View {
    let label: Label
    let isPressed: Bool

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        label
            .font(.body.weight(.semibold))
            .foregroundStyle(colorScheme == .dark ? .black : .white)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background {
                Capsule().fill(ink.opacity(strength))
            }
            .contentShape(.capsule)
    }

    private var ink: Color {
        colorScheme == .dark ? .white : .black
    }

    private var strength: Double {
        guard isEnabled else {
            return 0.25
        }
        return isPressed ? 0.75 : 1
    }
}
#endif
