import AssentKit
import Foundation
import Testing

@Suite("JSON Schema")
struct JSONSchemaTests {
    @Test("Encodes what model servers expect", arguments: [
        (JSONSchema.string(), #"{"type":"string"}"#),
        (.string(description: "d", oneOf: ["a", "b"]), #"{"description":"d","enum":["a","b"],"type":"string"}"#),
        (.integer(description: "d"), #"{"description":"d","type":"integer"}"#),
        (.number(description: "d"), #"{"description":"d","type":"number"}"#),
        (.boolean(description: "d"), #"{"description":"d","type":"boolean"}"#),
        (.array(items: .integer(), description: "d"), #"{"description":"d","items":{"type":"integer"},"type":"array"}"#),
        (
            .object([.init("a", .integer()), .init("b", .boolean(), isRequired: false)], description: "d"),
            #"{"additionalProperties":false,"description":"d","properties":{"a":{"type":"integer"},"b":{"type":"boolean"}},"#
                + #""required":["a"],"type":"object"}"#
        ),
    ])
    func encoding(schema: JSONSchema, json: String) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys

        #expect(try encoder.encode(schema) == Data(json.utf8))
    }

    @Test("Keeps the first of two properties with one name")
    func duplicate() throws {
        let schema = JSONSchema.object([.init("a", .integer()), .init("a", .boolean(), isRequired: false)])
        let single = JSONSchema.object([.init("a", .integer())])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys

        #expect(try encoder.encode(schema) == encoder.encode(single))
    }
}
