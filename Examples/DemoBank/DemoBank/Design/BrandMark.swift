import SwiftUI

struct BrandMark: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark")
                .font(.system(size: 13, weight: .heavy))
                .foregroundStyle(.mint)
                .frame(width: 28, height: 28)
                .background(.black, in: .rect(cornerRadius: 9))
            Text(verbatim: "Demo Bank").font(.headline)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
