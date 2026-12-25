#if canImport(SwiftUI)
import AssentKit
import SwiftUI

struct FieldList: View {
    let fields: [ReviewField]

    var body: some View {
        if !fields.isEmpty {
            VStack(spacing: 0) {
                ForEach(Array(fields.enumerated()), id: \.offset) { index, field in
                    if index > 0 {
                        Divider().padding(.leading, 18)
                    }
                    FieldRow(field: field)
                }
            }
            .background(Color.reviewCard, in: .rect(cornerRadius: 24))
        }
    }
}
#endif
