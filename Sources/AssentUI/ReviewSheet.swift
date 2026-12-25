#if canImport(SwiftUI)
import AssentKit
import SwiftUI

/// The review itself. Use it directly to show an approval somewhere other than a sheet.
///
/// The button that approves works once the person has seen the whole review. When there is something to warn
/// about, refusing becomes the prominent choice.
public struct ReviewSheet: View {
    /// A sheet that appears under a moving finger must not be approved by that same tap.
    static let armingDelay: Duration = .milliseconds(600)

    private let review: Review
    private let provenance: Provenance
    private let onDecision: (Decision) -> Void

    @State private var isArmed = false
    @State private var hasSeenEnd = false
    @State private var contentHeight: CGFloat = 0
    @State private var buttonsHeight: CGFloat = 0

    public init(review: Review, provenance: Provenance, onDecision: @escaping (Decision) -> Void) {
        self.review = review
        self.provenance = provenance
        self.onDecision = onDecision
    }

    public var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                content
                    .onGeometryChange(for: Bool.self, of: Self.isEndVisible) { isVisible in
                        hasSeenEnd = hasSeenEnd || isVisible
                    }
                    .onGeometryChange(for: CGFloat.self, of: \.size.height) { contentHeight = $0 }
            }
            .scrollBounceBehavior(.basedOnSize)
            ReviewButtons(
                approveLabel: review.approveLabel,
                needsCare: needsCare,
                hasSeenEnd: hasSeenEnd,
                isArmed: isArmed,
                onDecision: onDecision
            )
            .onGeometryChange(for: CGFloat.self, of: \.size.height) { buttonsHeight = $0 }
        }
        .reviewPresentation(height: contentHeight + buttonsHeight, needsCare: needsCare)
        .task {
            try? await Task.sleep(for: Self.armingDelay)
            isArmed = !Task.isCancelled
        }
    }

    private var needsCare: Bool {
        !warnings.isEmpty
    }

    private var content: some View {
        VStack(spacing: 12) {
            ReviewHeader(title: review.title, headline: review.headline, needsCare: needsCare)
                .padding(.bottom, 12)
            WarningList(warnings: warnings)
            FieldList(fields: review.fields)
        }
        .padding(.horizontal, 16)
        .padding(.top, 36)
        .padding(.bottom, 16)
    }

    private var warnings: [Text] {
        let injected = provenance == .model(readUntrustedContent: true)
            ? [Text("Suggested by AI after it read text written by other people", bundle: .module)]
            : []
        return injected + review.warnings.map { Text(verbatim: $0.value) }
    }

    nonisolated private static func isEndVisible(_ content: GeometryProxy) -> Bool {
        guard let visible = content.bounds(of: .scrollView) else {
            return false
        }
        return content.size.height <= visible.maxY + 1
    }
}
#endif
