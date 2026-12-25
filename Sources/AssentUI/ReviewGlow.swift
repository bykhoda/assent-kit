#if canImport(SwiftUI)
import SwiftUI

/// Soft light behind the header: calm by default, warm when there is something to warn about.
struct ReviewGlow: View {
    let needsCare: Bool

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: -80) {
            Circle().fill(needsCare ? .orange : .mint)
            Circle().fill(needsCare ? .red : .blue)
        }
        .frame(height: 260)
        .offset(y: -130)
        .blur(radius: 70)
        .opacity(colorScheme == .dark ? 0.28 : 0.34)
        .accessibilityHidden(true)
    }
}
#endif
