import SwiftUI

/// Soft colored light at the top of a screen.
struct Glow: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Circle().fill(.mint).frame(width: 320).offset(x: -120, y: -40)
            Circle().fill(.orange).frame(width: 280).offset(x: 140, y: -90)
            Circle().fill(.blue).frame(width: 260).offset(x: 30, y: 90)
        }
        .blur(radius: 80)
        .opacity(colorScheme == .dark ? 0.26 : 0.3)
        .frame(height: 320)
        .accessibilityHidden(true)
    }
}
