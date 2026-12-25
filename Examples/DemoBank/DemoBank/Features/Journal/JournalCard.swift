import AssentKit
import SwiftUI

struct JournalCard: View {
    let record: JournalRecord

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Badge(content: .symbol(record.outcome.systemImage), color: record.outcome.color)
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline) {
                    Text(record.outcome.title)
                    Spacer(minLength: 12)
                    if let headline = record.review?.headline {
                        Text(verbatim: headline.value).monospacedDigit()
                    }
                }
                .font(.body.weight(.semibold))
                if let title = record.review?.title {
                    Text(verbatim: title.value)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: 4) {
                    Text(record.provenance.title)
                    Text(verbatim: "·")
                    Text(record.date, format: .dateTime.hour().minute())
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 3)
            }
        }
        .padding(14)
        .card()
        .accessibilityElement(children: .combine)
    }
}

private extension JournalRecord.Outcome {
    var title: LocalizedStringKey {
        switch self {
        case .done:
            "Done"
        case .declined:
            "You declined"
        case .stopped(.expired):
            "Time ran out"
        case .stopped(.authenticationFailed):
            "Identity not confirmed"
        case .stopped:
            "Not carried out"
        case .unknown:
            "May have taken effect"
        }
    }

    var systemImage: String {
        switch self {
        case .done:
            "checkmark"
        case .declined:
            "xmark"
        case .stopped(.expired):
            "clock"
        case .stopped:
            "minus"
        case .unknown:
            "exclamationmark"
        }
    }

    var color: Color {
        switch self {
        case .done:
            .green
        case .declined:
            .red
        case .stopped:
            .gray
        case .unknown:
            .orange
        }
    }
}

private extension Provenance {
    var title: LocalizedStringKey {
        switch self {
        case .person:
            "Asked by you"
        case .assistant:
            "Through Siri"
        case .model(readUntrustedContent: false):
            "Suggested by AI"
        case .model(readUntrustedContent: true):
            "Suggested by AI after untrusted text"
        }
    }
}
