# Threat model

What is protected: actions that cost something to undo. Payments, deletions, messages sent in someone's name.

Who is not trusted: the model, everything it has read, and everything it writes. Trusted are the app's own data, the code of the app and the person holding the device.

## Considered attacks

| Attack | Defence | Test |
| --- | --- | --- |
| Text in a payment note tells the model to transfer money | The person sees the account and the amount from the plan, and a notice that the model had read other people's text. Authentication cannot be turned off for such proposals | `hijacked`, `reviewOnly` |
| A developer calls the dangerous function directly, on purpose or by mistake | It needs an `Approval`, whose initializer is not visible outside the package | `ApprovalMadeByHand`, `PerformedWithoutApproval` |
| One approval is used for two payments | `Approval` is not copyable, passing it on consumes it | `ApprovalSpentTwice`, `ApprovalKeptForLater` |
| An approval for one thing is used for another | The approval is typed by the plan and carries it | `ApprovalForAnotherPlan` |
| The same request is delivered twice | A proposal is approved at most once, and its id is the idempotency key for the server | `replay`, `idempotency` |
| The details change between reading and approving | The plan is made again and compared | `planChanges` |
| Invisible or reordering characters disguise an amount or an account | Removed from everything that is shown | `hidden`, `idempotent` |
| Long text or stacked marks push the facts off the screen | Line breaks become spaces, length and marks are capped. The sheet can be approved only after its end was visible | `whitespace`, `long`, `marks` |
| A blank label hides what is being approved | A review with an empty title, label or value is not shown | `unreadableReview` |
| The model asks again and again until the person gives in | One review at a time, and a pause after three refusals in a row that only the app can lift | `busy`, `paused` |
| The sheet appears under a finger that was about to tap something else | The button works after 0.6 s | |
| The phone is left with a review open | The review is withdrawn after two minutes | `lifetime`, `unanswered` |
| An answer to one review is applied to the next | Answers carry the id of the review | `staleAnswer` |
| An action without a trace | The approval is recorded before the action starts | `journalFails` |
| The model learns internals from error messages | It gets fixed sentences. Only `ProposalProblem` is passed on | `otherErrors` |
| Siri runs a payment on a locked phone | `IntentAuthenticator` refuses intents that do not require authentication | `policies` |

`ApprovalMadeByHand` and the other names in capitals are files in `Tests/CompileFailures`. CI checks that they do not compile, and that they fail for the right reason.

## Not covered

- **A person who approves without reading.** Keep reviews short, and ask only about things that matter.
- **Look-alike letters.** A Cyrillic “а” in a Latin name is not marked. Show the account next to the name.
- **What the model reads.** The library guards actions, not data. A model that sees the account can repeat it to its server.
- **Read-only tools.** They run without asking. A tool that sends its arguments somewhere is not read-only, make it an action.
- **A wrong plan.** If `plan(for:)` copies the model's text instead of looking it up, the review shows the model's words as facts. Use `.unverified` for anything the app did not check.
- **A reviewer that lies.** An app can write a `Reviewer` that always approves. It is one place to look at in a code review instead of every call.
- **A modified app or a jailbroken device.** The compiler protects against mistakes and injected text, not against someone who can change the binary. The server has to check rights, limits and the idempotency key itself.
- **Other ways to the same server.** Whoever has the person's session token can call the API without the app.
