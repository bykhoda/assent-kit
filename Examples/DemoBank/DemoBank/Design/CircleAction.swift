import SwiftUI

struct CircleAction: View {
    let title: LocalizedStringKey
    let systemImage: String
    var isProminent = false
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            VStack(spacing: 9) {
                Image(systemName: systemImage)
                    .font(.system(size: 21, weight: .medium))
                    .foregroundStyle(isProminent ? Color(uiColor: .systemBackground) : .primary)
                    .frame(width: 60, height: 60)
                    .background(isProminent ? Color.primary : Color(uiColor: .secondarySystemGroupedBackground), in: .circle)
                Text(title)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.primary)
            }
            .frame(minWidth: 84)
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(.plain)
    }
}
