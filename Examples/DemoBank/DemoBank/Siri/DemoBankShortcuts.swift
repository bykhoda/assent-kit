import AppIntents

struct DemoBankShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: TransferIntent(),
            phrases: [
                "Send money to \(\.$recipient) in \(.applicationName)",
                "Transfer money in \(.applicationName)",
            ],
            shortTitle: "Transfer Money",
            systemImageName: "arrow.up.right"
        )
        AppShortcut(
            intent: BlockCardIntent(),
            phrases: ["Block my card in \(.applicationName)"],
            shortTitle: "Block the Card",
            systemImageName: "lock"
        )
    }
}
