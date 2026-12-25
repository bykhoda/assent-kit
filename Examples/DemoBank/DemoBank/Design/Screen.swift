import SwiftUI

/// The common background of the tabs.
struct Screen: ViewModifier {
    func body(content: Content) -> some View {
        content.background(alignment: .top) {
            ZStack(alignment: .top) {
                Color(uiColor: .systemGroupedBackground)
                Glow()
            }
            .ignoresSafeArea()
        }
    }
}

extension View {
    func screen() -> some View {
        modifier(Screen())
    }

    func card() -> some View {
        background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 24))
    }
}
