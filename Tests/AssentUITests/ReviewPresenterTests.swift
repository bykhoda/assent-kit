#if canImport(SwiftUI)
import AssentKit
import AssentUI
import Testing

@MainActor
@Suite("Review presenter")
struct ReviewPresenterTests {
    private func present(_ title: DisplayText, in presenter: ReviewPresenter) async throws -> (PresentedReview, Task<Decision, Never>) {
        let previous = presenter.current?.id
        let decision = Task { await presenter.decision(on: Review(title: title), from: .assistant) }
        while presenter.current == nil || presenter.current?.id == previous {
            await Task.yield()
        }
        return (try #require(presenter.current), decision)
    }

    @Test("Returns the person's answer and takes the review off the screen", arguments: [Decision.approve, .decline])
    func answers(answer: Decision) async throws {
        let presenter = ReviewPresenter()
        let (review, decision) = try await present("Transfer", in: presenter)
        #expect(review.review.title == "Transfer")
        #expect(review.provenance == .assistant)

        presenter.answer(answer, to: review.id)

        #expect(await decision.value == answer)
        #expect(presenter.current == nil)
    }

    @Test("An answer to an earlier review does not approve the next one")
    func staleAnswer() async throws {
        let presenter = ReviewPresenter()
        let (first, firstDecision) = try await present("First", in: presenter)
        let (second, secondDecision) = try await present("Second", in: presenter)
        #expect(await firstDecision.value == .decline)

        presenter.answer(.approve, to: first.id)
        #expect(presenter.current?.id == second.id)

        presenter.answer(.decline, to: second.id)
        #expect(await secondDecision.value == .decline)
    }

    @Test("Cancelling the task declines")
    func cancellation() async throws {
        let presenter = ReviewPresenter()
        let (_, decision) = try await present("Transfer", in: presenter)

        decision.cancel()

        #expect(await decision.value == .decline)
        #expect(presenter.current == nil)
    }

    @Test("A task that is already cancelled shows nothing")
    func cancelledBefore() async {
        let presenter = ReviewPresenter()
        let decision = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            return await presenter.decision(on: Review(title: "Transfer"), from: .person)
        }

        #expect(await decision.value == .decline)
        #expect(presenter.current == nil)
    }

    @Test("Does not outlive its owner")
    func leaks() async throws {
        weak var weakPresenter: ReviewPresenter?
        do {
            let presenter = ReviewPresenter()
            weakPresenter = presenter
            let (review, decision) = try await present("Transfer", in: presenter)
            presenter.answer(.approve, to: review.id)
            _ = await decision.value
        }
        #expect(weakPresenter == nil)
    }
}
#endif
