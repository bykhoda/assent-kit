#if canImport(SwiftUI)
import AssentKit
import SwiftUI

struct ReviewHeader: View {
    let title: DisplayText
    let headline: DisplayText?
    let needsCare: Bool

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: needsCare ? "exclamationmark.shield.fill" : "checkmark.shield.fill")
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(needsCare ? AnyShapeStyle(.orange) : AnyShapeStyle(.primary))
                .frame(width: 60, height: 60)
                .background(Color.reviewCard, in: .circle)
                .padding(.bottom, 10)
                .accessibilityHidden(true)
            if let headline {
                titleText
                    .font(.body)
                    .foregroundStyle(.secondary)
                Text(verbatim: headline.value)
                    .font(.system(.largeTitle, weight: .semibold))
                    .minimumScaleFactor(0.5)
            } else {
                titleText.font(.title2.weight(.semibold))
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    private var titleText: some View {
        Text(verbatim: title.value).accessibilityAddTraits(.isHeader)
    }
}
#endif
