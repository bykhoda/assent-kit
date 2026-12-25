/// One line of a ``Review``.
public struct ReviewField: Hashable, Sendable, Codable {
    public enum Trust: String, Hashable, Sendable, Codable {
        /// The app took the value from its own data.
        case verified

        /// The value was written by a model or by someone else and is shown as a quotation.
        case unverified
    }

    public let label: DisplayText
    public let value: DisplayText
    public let trust: Trust

    public init(_ label: DisplayText, _ value: DisplayText, trust: Trust = .verified) {
        self.label = label
        self.value = value
        self.trust = trust
    }
}
