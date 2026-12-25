#if canImport(SwiftUI)
import SwiftUI

struct ProminentReviewButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(Color.reviewCanvas)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Color.primary, in: .capsule)
            .contentShape(.capsule)
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.3)
            .animation(.easeOut(duration: 0.2), value: isEnabled)
    }
}
#endif
