#if compiler(>=6.2) && (os(macOS) || os(Linux))
import AssentKit
import Foundation
import Testing

@Suite("Programming errors stop the app")
struct PreconditionTests {
    @Test("A name no server would accept")
    func actionName() async {
        await #expect(processExitsWith: .failure) {
            let name: ActionName = "send money"
            print(name)
        }
    }

    @Test("Limits that would let nobody approve")
    func limits() async {
        await #expect(processExitsWith: .failure) {
            _ = GateLimits(reviewLifetime: .zero)
        }
        await #expect(processExitsWith: .failure) {
            _ = GateLimits(declinesBeforePause: 0)
        }
    }

    @Test("Two tools with one name")
    func duplicateTool() async {
        await #expect(processExitsWith: .failure) {
            var catalog = ActionCatalog()
            for _ in 0..<2 {
                let tool = ToolDefinition(name: "echo", description: "", parameters: .object([]))
                catalog.addReader(tool) { (text: String) in text }
            }
        }
    }
}
#endif
