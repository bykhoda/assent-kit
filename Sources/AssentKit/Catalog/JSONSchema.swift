/// The part of JSON Schema that models understand for tool arguments.
public indirect enum JSONSchema: Hashable, Sendable {
    case string(description: String? = nil, oneOf: [String]? = nil)
    case integer(description: String? = nil)
    case number(description: String? = nil)
    case boolean(description: String? = nil)
    case array(items: Self, description: String? = nil)
    case object([Property], description: String? = nil)

    public struct Property: Hashable, Sendable {
        public let name: String
        public let schema: JSONSchema
        public let isRequired: Bool

        public init(_ name: String, _ schema: JSONSchema, isRequired: Bool = true) {
            self.name = name
            self.schema = schema
            self.isRequired = isRequired
        }
    }
}

extension JSONSchema: Encodable {
    private enum Key: String, CodingKey {
        case type
        case description
        case oneOf = "enum"
        case items
        case properties
        case required
        case additionalProperties
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: Key.self)
        switch self {
        case let .string(description, oneOf):
            try container.encode("string", forKey: .type)
            try container.encodeIfPresent(oneOf, forKey: .oneOf)
            try container.encodeIfPresent(description, forKey: .description)
        case let .integer(description):
            try container.encode("integer", forKey: .type)
            try container.encodeIfPresent(description, forKey: .description)
        case let .number(description):
            try container.encode("number", forKey: .type)
            try container.encodeIfPresent(description, forKey: .description)
        case let .boolean(description):
            try container.encode("boolean", forKey: .type)
            try container.encodeIfPresent(description, forKey: .description)
        case let .array(items, description):
            try container.encode("array", forKey: .type)
            try container.encode(items, forKey: .items)
            try container.encodeIfPresent(description, forKey: .description)
        case let .object(properties, description):
            try container.encode("object", forKey: .type)
            try container.encode(Self.schemas(of: properties), forKey: .properties)
            try container.encode(properties.filter(\.isRequired).map(\.name), forKey: .required)
            try container.encode(false, forKey: .additionalProperties)
            try container.encodeIfPresent(description, forKey: .description)
        }
    }

    private static func schemas(of properties: [Property]) -> [String: Self] {
        Dictionary(properties.map { ($0.name, $0.schema) }) { first, _ in first }
    }
}
