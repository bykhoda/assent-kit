@testable import AssentKit
import Foundation
import Testing

@Suite("Display text")
struct DisplayTextTests {
    @Test("Ordinary text in any language is left alone", arguments: [
        "Transfer to Mum",
        "Перевод маме: 5\u{00A0}000 ₸",
        "Аударым: Әже",
        "العربية",
        "می\u{200C}خواهم",
        "👨‍👩‍👧 ❤️",
        "Việt Nam",
        "e\u{301}",
    ])
    func ordinary(text: String) {
        #expect(DisplayText(text).value == text)
        #expect(!DisplayText(text).hadHiddenCharacters)
    }

    @Test("Characters that hide or reorder text are removed", arguments: [
        "\u{202E}", "\u{202A}", "\u{2066}", "\u{2069}", "\u{200B}", "\u{200E}", "\u{200F}", "\u{061C}",
        "\u{2060}", "\u{FEFF}", "\u{00AD}", "\u{0000}", "\u{001B}", "\u{007F}", "\u{3164}", "\u{E0041}", "\u{E0101}",
    ])
    func hidden(character: String) {
        let text = DisplayText("50\(character)00")

        #expect(text.value == "5000")
        #expect(text.hadHiddenCharacters)
    }

    @Test("Line breaks and runs of spaces cannot push text off the screen", arguments: [
        "Mum\n\n\n\nAccount", "Mum\r\nAccount", "Mum\u{2028}Account", "Mum\u{2029}Account", "Mum\t \tAccount",
        "\n Mum Account \n", "Mum\u{85}Account",
    ])
    func whitespace(text: String) {
        #expect(DisplayText(text).value == "Mum Account")
        #expect(!DisplayText(text).hadHiddenCharacters)
    }

    @Test("Long text is cut and marked")
    func long() {
        let limit = DisplayText.characterLimit

        #expect(DisplayText(String(repeating: "a", count: limit)).value == String(repeating: "a", count: limit))
        #expect(DisplayText(String(repeating: "a", count: limit + 1)).value == String(repeating: "a", count: limit - 1) + "…")
    }

    @Test("Stacked marks cannot cover the lines around them")
    func marks() {
        let text = DisplayText("a" + String(repeating: "\u{301}", count: 50) + "b" + String(repeating: "\u{20DD}", count: 5))

        #expect(text.value.unicodeScalars.count == 10)
        #expect(text.hadHiddenCharacters)
    }

    @Test("Marks after a space neither merge words nor count as stacked")
    func marksAfterSpace() {
        let text = "a\u{301}\u{301}\u{301}\u{301} \u{301} b"

        #expect(DisplayText(text).value.unicodeScalars.elementsEqual(text.unicodeScalars))
        #expect(!DisplayText(text).hadHiddenCharacters)
    }

    @Test("Text of any size is handled in bounded time")
    func huge() {
        let text = DisplayText(String(repeating: "\u{200D}", count: 5_000_000))

        #expect(text.value.unicodeScalars.count <= DisplayTextCleaner.scalarLimit)
    }

    @Test("Cleaning twice changes nothing")
    func idempotent() {
        var random = SplitMix64(seed: 7)
        let alphabet: [Unicode.Scalar] = ["a", "ж", " ", "\n", "\u{202E}", "\u{301}", "\u{200D}", "👩", "\u{FE0F}", "\u{A0}"]
        for _ in 0..<2_000 {
            let scalars = (0..<Int.random(in: 0...30, using: &random)).map { _ in alphabet.randomElement(using: &random) ?? "a" }
            let once = DisplayText(String(String.UnicodeScalarView(scalars)))
            let twice = DisplayText(once.value)

            #expect(twice.value == once.value)
            #expect(!twice.hadHiddenCharacters)
            #expect(!once.value.unicodeScalars.contains { $0.properties.isBidiControl || $0 == "\n" })
        }
    }

    @Test("Decoded text is cleaned too")
    func codable() throws {
        let decoded = try JSONDecoder().decode([DisplayText].self, from: Data(#"["a\u202Eb"]"#.utf8))

        #expect(decoded.map(\.value) == ["ab"])
        #expect(try JSONEncoder().encode(decoded) == Data(#"["ab"]"#.utf8))
        #expect("\(decoded[0])" == "ab")
    }
}

private struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}
