#if canImport(SwiftUI)
import SwiftUI

extension View {
    /// Shows a sheet whenever something asks the presenter for approval. Attach it once, at the root of the scene.
    public func assentReview(_ presenter: ReviewPresenter) -> some View {
        modifier(ReviewSheetModifier(presenter: presenter))
    }
}

private struct ReviewSheetModifier: ViewModifier {
    let presenter: ReviewPresenter

    func body(content: Content) -> some View {
        content.sheet(item: presented) { presented in
            ReviewSheet(review: presented.review, provenance: presented.provenance) { decision in
                presenter.answer(decision, to: presented.id)
            }
        }
    }

    private var presented: Binding<PresentedReview?> {
        let current = presenter.current
        return Binding {
            presenter.current
        } set: { newValue in
            if newValue == nil, let current {
                presenter.answer(.decline, to: current.id)
            }
        }
    }
}
#endif
