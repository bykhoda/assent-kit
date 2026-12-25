#if canImport(SwiftUI)
import AssentKit
import SwiftUI

struct FieldRow: View {
    let field: ReviewField

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                label
                Spacer(minLength: 0)
                value(alignment: .trailing).fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                label
                value(alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.subheadline)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }

    private var label: some View {
        Text(verbatim: field.label.value).foregroundStyle(.secondary)
    }

    private func value(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 3) {
            switch field.trust {
            case .verified:
                Text(verbatim: field.value.value).fontWeight(.medium)
            case .unverified:
                Text(verbatim: "“\(field.value.value)”").italic()
                Text("Not checked by the app", bundle: .module)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
#endif
