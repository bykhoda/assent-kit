#if canImport(SwiftUI)
import AssentKit
import SwiftUI

struct FieldList: View {
    let fields: [ReviewField]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(Array(fields.enumerated()), id: \.offset) { _, field in
                VStack(alignment: .leading, spacing: 4) {
                    Text(verbatim: field.label.value)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    value(of: field)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    @ViewBuilder
    private func value(of field: ReviewField) -> some View {
        switch field.trust {
        case .verified:
            Text(verbatim: field.value.value)
                .font(.body.weight(.medium))
        case .unverified:
            Text(verbatim: "“\(field.value.value)”")
                .italic()
            Label {
                Text("Not checked by the app", bundle: .module)
            } icon: {
                Image(systemName: "quote.bubble")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}
#endif
