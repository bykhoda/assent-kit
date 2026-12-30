import SwiftUI

/// Puts the keyboard away on a tap outside the field or on a scroll.
///
/// Buttons under the finger still work, rows of a `List` or a `Form` do not: use `scrollDismissesKeyboard` there.
struct KeyboardDismissal: ViewModifier {
    let isEditing: FocusState<Bool>.Binding

    func body(content: Content) -> some View {
        content
            .scrollDismissesKeyboard(.interactively)
            .contentShape(.rect)
            .simultaneousGesture(
                TapGesture().onEnded {
                    isEditing.wrappedValue = false
                }
            )
    }
}

extension View {
    func dismissesKeyboard(_ isEditing: FocusState<Bool>.Binding) -> some View {
        modifier(KeyboardDismissal(isEditing: isEditing))
    }
}
