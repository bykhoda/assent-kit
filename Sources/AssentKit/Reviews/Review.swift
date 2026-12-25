/// What the person reads before deciding.
public struct Review: Hashable, Sendable, Codable {
    public let title: DisplayText
    public let fields: [ReviewField]
    public let warnings: [DisplayText]

    /// The verb on the button, such as "Send". `nil` uses the wording of the channel.
    public let approveLabel: DisplayText?

    public init(
        title: DisplayText,
        fields: [ReviewField] = [],
        warnings: [DisplayText] = [],
        approveLabel: DisplayText? = nil
    ) {
        self.title = title
        self.fields = fields
        self.warnings = warnings
        self.approveLabel = approveLabel
    }
}

extension Review {
    /// The whole review as sentences, for channels that speak.
    public var spokenText: String {
        let sentences = [title.value] + fields.map { "\($0.label): \($0.value)" } + warnings.map(\.value)
        return sentences.map { $0.last?.isPunctuation == true ? $0 : $0 + "." }.joined(separator: " ")
    }

    var isReadable: Bool {
        !title.isEmpty
            && approveLabel?.isEmpty != true
            && !warnings.contains(where: \.isEmpty)
            && !fields.contains { $0.label.isEmpty || $0.value.isEmpty }
    }
}
