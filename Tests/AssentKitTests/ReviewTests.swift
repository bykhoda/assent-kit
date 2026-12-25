import AssentKit
import Testing

@Suite("Review")
struct ReviewTests {
    @Test("Reads aloud as sentences")
    func spokenText() {
        let review = Review(
            title: "Send to Mum?",
            headline: "5000",
            fields: [ReviewField("To", "Mum"), ReviewField("Note", "Thanks!", trust: .unverified)],
            warnings: ["New recipient"]
        )

        #expect(review.spokenText == "Send to Mum? 5000. To: Mum. Note: Thanks! New recipient.")
    }

    @Test("Fields are verified unless stated otherwise")
    func defaults() {
        #expect(ReviewField("To", "Mum").trust == .verified)
        #expect(Review(title: "Send").approveLabel == nil)
        #expect(Review(title: "Send").headline == nil)
    }
}
