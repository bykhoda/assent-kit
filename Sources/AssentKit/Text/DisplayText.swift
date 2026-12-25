/// Text that is safe to put in front of a person who is about to approve something.
///
/// Characters that hide or reorder text are removed, line breaks become spaces, and the length is capped,
/// so a value that came from a model or a third party cannot disguise what is being approved.
public struct DisplayText: Hashable, Sendable {
    public static let characterLimit = 200

    public let value: String

    /// `true` when the original contained characters a person could not have seen.
    public let hadHiddenCharacters: Bool

    public init(_ raw: String) {
        var cleaner = DisplayTextCleaner()
        cleaner.append(raw)
        value = cleaner.text(limitedTo: Self.characterLimit)
        hadHiddenCharacters = cleaner.removedHiddenCharacters
    }

    public var isEmpty: Bool {
        value.isEmpty
    }
}

extension DisplayText: ExpressibleByStringInterpolation {
    public init(stringLiteral value: String) {
        self.init(value)
    }
}

extension DisplayText: CustomStringConvertible {
    public var description: String {
        value
    }
}

extension DisplayText: Codable {
    public init(from decoder: any Decoder) throws {
        self.init(try decoder.singleValueContainer().decode(String.self))
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(value)
    }
}
