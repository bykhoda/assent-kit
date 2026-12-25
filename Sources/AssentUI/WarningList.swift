#if canImport(SwiftUI)
import SwiftUI

struct WarningList: View {
    let warnings: [Text]

    var body: some View {
        if !warnings.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(warnings.enumerated()), id: \.offset) { _, warning in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                            .accessibilityHidden(true)
                        warning.fontWeight(.medium)
                    }
                }
            }
            .font(.subheadline)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.orange.opacity(0.16), in: .rect(cornerRadius: 24))
        }
    }
}
#endif
