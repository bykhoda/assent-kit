@testable import AssentKit
import Testing

@Suite("Errors")
struct AssentErrorTests {
    @Test("Only a failure of the action itself may have taken effect", arguments: AssentError.Reason.allCases)
    func mayHaveTakenEffect(reason: AssentError.Reason) {
        #expect(AssentError(reason).mayHaveTakenEffect == (reason == .performFailed))
    }

    @Test("The model is told plainly whether anything was done", arguments: AssentError.Reason.allCases)
    func explanation(reason: AssentError.Reason) {
        let explanation = AssentError(reason).explanationForModel

        #expect(explanation.hasPrefix("Nothing was done.") == (reason != .performFailed))
        #expect(explanation.contains("may have taken effect") == (reason == .performFailed))
    }

    @Test("The model sees a problem that was written for it")
    func proposalProblem() {
        let error = AssentError(.planningFailed, underlying: ProposalProblem("There is no contact named Bob."))

        #expect(error.explanationForModel == "Nothing was done. There is no contact named Bob.")
    }

    @Test("The model does not see anything else")
    func otherErrors() {
        struct Secret: Error {}

        let planning = AssentError(.planningFailed, underlying: Secret())
        let performing = AssentError(.performFailed, underlying: ProposalProblem("Server 10.0.0.1 is down"))

        #expect(planning.explanationForModel == AssentError(.planningFailed).explanationForModel)
        #expect(performing.explanationForModel == AssentError(.performFailed).explanationForModel)
    }
}
