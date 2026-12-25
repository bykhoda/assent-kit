@MainActor
protocol HomeRoutable: AnyObject {
    func openAssistant(draft: String)
    func openSettings()
}
