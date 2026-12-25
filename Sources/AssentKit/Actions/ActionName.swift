/// A stable name of an action: 1–64 Latin letters, digits, `_` or `-`.
///
/// The same name identifies the tool for a model and the action in the journal.
public struct ActionName: Hashable, Sendable {
    public static let lengthLimit = 64

    public let value: String

    public init?(_ value: String) {
        let isAllowed = value.utf8.allSatisfy { byte in
            switch byte {
            case UInt8(ascii: "a")...UInt8(ascii: "z"),
                 UInt8(ascii: "A")...UInt8(ascii: "Z"),
                 UInt8(ascii: "0")...UInt8(ascii: "9"),
                 UInt8(ascii: "_"),
                 UInt8(ascii: "-"):
                true
            default:
                false
            }
        }
        guard isAllowed, (1...Self.lengthLimit).contains(value.utf8.count) else {
            return nil
        }
        self.value = value
    }
}

extension ActionName: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        guard let name = Self(value) else {
            preconditionFailure("'\(value)' is not a valid action name")
        }
        self = name
    }
}

extension ActionName: CustomStringConvertible {
    public var description: String {
        value
    }
}

extension ActionName: Codable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        guard let name = Self(try container.decode(String.self)) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Not a valid action name")
        }
        self = name
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(value)
    }
}
