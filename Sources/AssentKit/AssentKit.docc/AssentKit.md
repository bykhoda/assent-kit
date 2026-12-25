# ``AssentKit``

Let an AI assistant act inside your app without letting it act alone.

## Overview

A model proposes, your app checks, a person approves. Describe what can be done as a ``GuardedAction`` and run it through one ``AssentGate``. The function that does the work receives an ``Approval``, which only the gate can create, so code that skips the person does not compile.

```swift
let receipt = try await gate.run(
    TransferMoney(bank: bank),
    proposal: Proposal(arguments, provenance: .model(readUntrustedContent: true)),
    through: channel
)
```

If ``AssentError/mayHaveTakenEffect`` is `true`, the action was started and its result is unknown. In every other case nothing was done.

## Topics

### Describing an action

- ``GuardedAction``
- ``ActionName``
- ``Requirement``
- ``ProposalProblem``

### Running it

- ``AssentGate``
- ``GateLimits``
- ``AssentError``
- ``Proposal``
- ``Provenance``
- ``Approval``

### Asking the person

- ``ApprovalChannel``
- ``Reviewer``
- ``Authenticator``
- ``Decision``
- ``Review``
- ``ReviewField``
- ``DisplayText``

### Offering actions to a model

- ``ActionCatalog``
- ``ActionContext``
- ``UntrustedContentTracker``
- ``ToolDefinition``
- ``ToolCall``
- ``JSONSchema``

### Keeping a record

- ``Journal``
- ``JournalEntry``
- ``FileJournal``
- ``InMemoryJournal``
