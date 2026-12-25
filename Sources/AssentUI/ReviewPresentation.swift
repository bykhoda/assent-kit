#if canImport(SwiftUI)
import SwiftUI

/// Makes the sheet as tall as the review, so that a short one needs no scrolling.
struct ReviewPresentation: ViewModifier {
    let height: CGFloat
    let needsCare: Bool

    func body(content: Content) -> some View {
        content
            #if os(macOS)
            .frame(width: 400, height: min(max(height, 240), 640))
            .background(background)
            #else
            .presentationDetents(height > 0 ? [.height(height)] : [.medium])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(38)
            .presentationBackground { background }
            #endif
    }

    private var background: some View {
        ZStack(alignment: .top) {
            Color.reviewCanvas
            ReviewGlow(needsCare: needsCare)
        }
        .clipped()
    }
}

extension View {
    func reviewPresentation(height: CGFloat, needsCare: Bool) -> some View {
        modifier(ReviewPresentation(height: height, needsCare: needsCare))
    }
}
#endif
