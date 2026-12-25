import AssentKit
import AssentLocalAuthentication
import AssentUI
import Foundation

@MainActor
struct AppDependencies {
    let bank: any Bank
    let gate: AssentGate
    let journal: FileJournal
    let presenter: ReviewPresenter
    let settings: any AssistantSettingsStore

    static func live() -> Self {
        let journal = FileJournal(url: URL.documentsDirectory.appending(path: "journal.jsonl"))
        return Self(
            bank: InMemoryBank.demo(),
            gate: AssentGate(journal: journal),
            journal: journal,
            presenter: ReviewPresenter(),
            settings: UserDefaultsAssistantSettingsStore()
        )
    }
}
