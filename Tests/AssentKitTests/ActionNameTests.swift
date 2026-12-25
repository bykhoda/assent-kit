import AssentKit
import Foundation
import Testing

@Suite("Action name")
struct ActionNameTests {
    @Test("Accepts names every model server accepts", arguments: ["a", "Z", "send_money", "card-block-2", "0", "9z"])
    func valid(name: String) {
        #expect(ActionName(name)?.value == name)
    }

    @Test("Rejects the rest", arguments: ["", " ", "send money", "send.money", "перевод", "a\n", "[", "`", "{", "@", "/", ":"])
    func invalid(name: String) {
        #expect(ActionName(name) == nil)
    }

    @Test("Is at most 64 characters long")
    func length() {
        #expect(ActionName(String(repeating: "a", count: 64)) != nil)
        #expect(ActionName(String(repeating: "a", count: 65)) == nil)
    }

    @Test("Survives coding and rejects a bad name while decoding")
    func codable() throws {
        let names: [ActionName] = ["transfer"]
        let data = try JSONEncoder().encode(names)

        #expect(try JSONDecoder().decode([ActionName].self, from: data) == names)
        #expect("\(names[0])" == "transfer")
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode([ActionName].self, from: Data(#"["send money"]"#.utf8))
        }
    }
}
