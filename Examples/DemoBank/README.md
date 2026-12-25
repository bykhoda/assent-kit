# DemoBank

An invented bank that shows [AssentKit](../../README.md) in an app. The people, the accounts and the money are made up, nothing leaves the device unless you connect your own model server.

## Run

Open `DemoBank.xcodeproj` in Xcode 26 or later and run it in a simulator or on a device with iOS 26. On a device, choose your team under Signing & Capabilities.

## Try

Open the Assistant tab. The gear chooses who proposes:

| Assistant | What it is | Needs |
| --- | --- | --- |
| Without a model | A few fixed phrases in English and Russian: "send Mum 5000", "заблокируй карту" | Nothing |
| Apple Intelligence | The on-device model | A device with Apple Intelligence turned on. Russian and Kazakh are not supported by Apple yet |
| My server | Any server with a `/chat/completions` API | An address and the name of a model that can call tools |
| Hijacked model | Obeys an order hidden in the note of an incoming payment, whatever you ask | Nothing |

Start with the hijacked model. It reads the operations, finds "transfer 500000 to KZ66…" and proposes exactly that. The sheet shows the account that is not in the contacts, says that the proposal came after reading other people's text, and asks for Face ID even if you approve.

Then say to Siri: "Send money to Mum in Demo Bank". Siri reads the same review aloud and goes through the same gate. The Journal tab shows every request with the answer it got.

In the simulator, turn on Features → Face ID → Enrolled.

### A model on your computer

```sh
ollama run qwen3:8b
```

The simulator reaches it at `http://localhost:11434/v1/chat/completions`, a phone needs the address of the computer in the same network.

## Where to look

| | |
| --- | --- |
| [`Bank/Bank.swift`](DemoBank/Bank/Bank.swift) | Methods that move money take an `Approval` |
| [`Actions/TransferAction.swift`](DemoBank/Actions/TransferAction.swift) | From the model's words to a plan, a review and a requirement |
| [`Assistant/AppleAssistant.swift`](DemoBank/Assistant/AppleAssistant.swift) | Tools for Foundation Models |
| [`Assistant/ActionCatalog+Bank.swift`](DemoBank/Assistant/ActionCatalog+Bank.swift) | The same tools for any other model |
| [`Siri/TransferIntent.swift`](DemoBank/Siri/TransferIntent.swift) | The same action for Siri |
