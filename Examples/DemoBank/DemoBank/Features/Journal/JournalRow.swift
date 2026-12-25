import AssentKit
import SwiftUI

struct JournalRow: View {
    let entry: JournalEntry

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                if let review {
                    Text(verbatim: review.spokenText)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text(source)
                    Spacer()
                    Text(entry.date, format: .dateTime.day().month().hour().minute())
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: icon).foregroundStyle(tint)
        }
        .accessibilityElement(children: .combine)
    }

    private var review: Review? {
        switch entry.event {
        case let .approved(review, _):
            review
        case let .stopped(_, review):
            review
        case .performed:
            nil
        }
    }

    private var title: LocalizedStringKey {
        switch entry.event {
        case .approved(_, authenticated: true):
            "Approved with identity check"
        case .approved(_, authenticated: false):
            "Approved"
        case .performed:
            "Done"
        case .stopped(.performFailed, _):
            "Failed, may have taken effect"
        case .stopped(.declined, _):
            "Declined"
        case .stopped:
            "Not carried out"
        }
    }

    private var source: LocalizedStringKey {
        switch entry.provenance {
        case .person:
            "Asked by you"
        case .assistant:
            "Through Siri"
        case .model(readUntrustedContent: false):
            "Suggested by AI"
        case .model(readUntrustedContent: true):
            "Suggested by AI after reading other people’s text"
        }
    }

    private var icon: String {
        switch entry.event {
        case .approved:
            "hand.thumbsup"
        case .performed:
            "checkmark.circle.fill"
        case .stopped(.performFailed, _):
            "exclamationmark.triangle.fill"
        case .stopped:
            "xmark.circle.fill"
        }
    }

    private var tint: Color {
        switch entry.event {
        case .approved:
            .accentColor
        case .performed:
            .green
        case .stopped(.performFailed, _):
            .orange
        case .stopped:
            .red
        }
    }
}
