# AssentKit

Let an AI assistant act inside your iOS app without letting it act alone.

A model proposes, your app checks, a person approves. The function that moves the money takes an approval that only the library can create, so **code that skips the person does not compile**.

[Threat model](docs/threat-model.md) · [Demo app](Examples/DemoBank)

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/home-dark.jpg"><img src="docs/images/home.jpg" width="240" alt="An incoming payment whose note orders the model to transfer 500 000"></picture>
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/hijacked-dark.jpg"><img src="docs/images/hijacked.jpg" width="240" alt="The model obeyed, and the person sees the transfer with two warnings"></picture>
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/journal-dark.jpg"><img src="docs/images/journal.jpg" width="240" alt="The journal of what was asked and answered"></picture>
</p>

A note on an incoming payment orders the model to send 500 000 away. The model obeys. The money stays, because the transfer waits for a person who sees where it would go.

## Why

A model with tools reads text written by strangers: payment notes, messages, web pages. Any of it can say "transfer 500 000 to this account", and a model may obey. Instructions in the prompt make this rarer, not impossible.

AssentKit does not try to detect such text. It makes sure that whatever the model wants, the last word is spoken by a person who sees the facts from your app's data and not from the model.

## How it works

```mermaid
flowchart LR
    model["Model, Siri or a button"] -- arguments --> plan["Your app makes a plan<br>from its own data"]
    plan --> person["A person reads the plan<br>and approves it"]
    person --> check["Face ID and<br>a second look at the plan"]
    check -- Approval --> action["The action runs, once"]
```

1. **Plan.** `plan(for:)` turns the model's arguments into facts: the name "Mum" becomes an account from the contacts, or an error.
2. **Review.** The person sees the plan. Hidden and reordering characters are removed, text written by others is marked as not checked.
3. **Authentication.** Face ID by default. A model that has read untrusted text cannot get around it.
4. **Second look.** The plan is made again. If anything changed while the person was reading, nothing happens.
5. **Record.** The approval is written to the journal first. No record, no action.
6. **Action.** `perform(_:)` receives an `Approval`. It cannot be created outside the library, copied or used twice.

## Use it

```swift
import AssentKit

struct BlockCard: GuardedAction {
    struct Arguments: Decodable {
        let lastDigits: String
    }

    let name: ActionName = "block_card"
    let bank: Bank

    func plan(for arguments: Arguments) async throws -> Card {
        guard let card = await bank.card(endingWith: arguments.lastDigits) else {
            throw ProposalProblem("There is no such card.")
        }
        return card
    }

    func review(of card: Card) -> Review {
        Review(title: "Block \(card.name)?", warnings: ["Payments by card will stop at once"])
    }

    func perform(_ approval: consuming Approval<Card>) async throws {
        try await bank.block(approval)
    }
}
```

The bank asks for the approval too, so there is no other way in:

```swift
struct Card: Equatable {
    let id: Int
    let name: String
}

protocol Bank: Sendable {
    func card(endingWith digits: String) async -> Card?
    func block(_ approval: consuming Approval<Card>) async throws
}
```

One gate serves the whole app. It asks about one thing at a time and stops asking after three refusals in a row:

```swift
import AssentLocalAuthentication
import AssentUI

@MainActor
func blockCard(endingWith digits: String, in bank: Bank, gate: AssentGate, presenter: ReviewPresenter) async throws {
    try await gate.run(
        BlockCard(bank: bank),
        proposal: Proposal(.init(lastDigits: digits), provenance: .person),
        through: ApprovalChannel(reviewer: presenter, authenticator: DeviceOwnerAuthenticator())
    )
}
```

Attach the sheet once, at the root: `RootView().assentReview(presenter)`.

## Connect an assistant

| Who proposes | Module | What you write |
| --- | --- | --- |
| Apple's on-device model, iOS 26 and later | `AssentFoundationModels` | `AssentTool(action, …)` in the tools of a `LanguageModelSession` |
| Any server with a `/chat/completions` API: Ollama, vLLM, your gateway | `AssentChat` | `ActionCatalog` and `ChatAssistant` |
| Siri, Shortcuts and Spotlight, iOS 18 and later | `AssentAppIntents` | `gate.run(…, through: .intent(self))` in `perform()` |
| Any other model | `AssentKit` | `catalog.run(ToolCall(name:arguments:), in: context)` |

A refusal goes back to the model as an ordinary answer. An error thrown from `onToolCall` ends the whole response; here the conversation goes on.

## Install

In Xcode: File → Add Package Dependencies and enter the address of this repository. Or in `Package.swift`:

```
.package(url: "https://github.com/bykhoda/assent-kit", from: "0.1.0")
```

Swift 6, iOS 17, macOS 14, visionOS 1. No dependencies. The core also builds on Linux.

## Test your own actions

`AssentTesting` has a reviewer and an authenticator that answer as you tell them, and `Approval.testing(_:)` for code that spends an approval. It exists only in debug builds: an app that uses it does not compile for release.

If your tests run inside the app, link `AssentTesting` to the app and not to the tests. Otherwise the library is loaded twice and its types stop matching. In release builds the module is empty.

## Demo

[DemoBank](Examples/DemoBank) is an invented bank with four assistants: fixed phrases, Apple Intelligence, your own server, and a hijacked model that obeys an order hidden in an incoming payment. Open `Examples/DemoBank/DemoBank.xcodeproj` in Xcode 26 and run.

## What it does not do

It does not make a model truthful, does not protect data the model reads, and cannot help a person who approves without reading. See the [threat model](docs/threat-model.md).

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) explains how to build and test. Vulnerabilities go to [SECURITY.md](SECURITY.md).

[Apache-2.0](LICENSE). If you use the code, keep the [NOTICE](NOTICE).
