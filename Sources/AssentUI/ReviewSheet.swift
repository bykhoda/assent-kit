#if canImport(SwiftUI)
import AssentKit
import SwiftUI

/// The review itself. Use it directly to show an approval somewhere other than a sheet.
///
/// The button that approves works once the person has seen the whole review.
public struct ReviewSheet: View {
    /// A sheet that appears under a moving finger must not be approved by that same tap.
    static let armingDelay: Duration = .milliseconds(600)

    private let review: Review
    private let provenance: Provenance
    private let onDecision: (Decision) -> Void

    @State private var isArmed = false
    @State private var hasSeenEnd = false

    public init(review: Review, provenance: Provenance, onDecision: @escaping (Decision) -> Void) {
        self.review = review
        self.provenance = provenance
        self.onDecision = onDecision
    }

    public var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                content.onGeometryChange(for: Bool.self, of: Self.isEndVisible) { isVisible in
                    hasSeenEnd = hasSeenEnd || isVisible
                }
            }
            buttons
        }
        .presentationDetents([.medium, .large])
        .task {
            try? await Task.sleep(for: Self.armingDelay)
            isArmed = !Task.isCancelled
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(verbatim: review.title.value)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            WarningList(warnings: warnings)
            if !review.fields.isEmpty {
                FieldList(fields: review.fields)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
    }

    private var warnings: [Text] {
        let injected = provenance == .model(readUntrustedContent: true)
            ? [Text("Suggested by AI after it read text written by other people", bundle: .module)]
            : []
        return injected + review.warnings.map { Text(verbatim: $0.value) }
    }

    private var buttons: some View {
        VStack(spacing: 12) {
            if !hasSeenEnd {
                Label {
                    Text("Scroll to the end to approve", bundle: .module)
                } icon: {
                    Image(systemName: "arrow.down")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            Button {
                onDecision(.approve)
            } label: {
                approveLabel.frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!isArmed || !hasSeenEnd)
            .accessibilityIdentifier("assent.approve")
            Button {
                onDecision(.decline)
            } label: {
                Text("Don’t allow", bundle: .module).frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("assent.decline")
        }
        .controlSize(.large)
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(.bar)
    }

    private var approveLabel: Text {
        review.approveLabel.map { Text(verbatim: $0.value) } ?? Text("Approve", bundle: .module)
    }

    nonisolated private static func isEndVisible(_ content: GeometryProxy) -> Bool {
        guard let visible = content.bounds(of: .scrollView) else {
            return false
        }
        return content.size.height <= visible.maxY + 1
    }
}
#endif
