import SwiftUI

struct SuggestionCard: View {
    let suggestion: Suggestion
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Badge(content: .symbol(suggestion.systemImage), color: suggestion.action == .ask ? .blue : .orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: suggestion.title)
                        .font(.body.weight(.medium))
                    Text(verbatim: suggestion.detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 12)
                Image(systemName: "arrow.up.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .card()
            .contentShape(.rect(cornerRadius: 24))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(suggestion.title)
    }
}
