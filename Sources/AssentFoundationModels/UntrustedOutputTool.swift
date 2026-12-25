#if canImport(FoundationModels)
import AssentKit
import FoundationModels

/// Wraps a tool that returns text the person did not write, so that later proposals are treated with suspicion.
@available(iOS 26, macOS 26, visionOS 26, *)
public struct UntrustedOutputTool<Base: Tool>: Tool {
    private let base: Base
    private let tracker: UntrustedContentTracker

    public init(_ base: Base, tracker: UntrustedContentTracker) {
        self.base = base
        self.tracker = tracker
    }

    public var name: String {
        base.name
    }

    public var description: String {
        base.description
    }

    public var parameters: GenerationSchema {
        base.parameters
    }

    public var includesSchemaInInstructions: Bool {
        base.includesSchemaInInstructions
    }

    public func call(arguments: Base.Arguments) async throws -> Base.Output {
        await tracker.markUntrustedContentRead()
        return try await base.call(arguments: arguments)
    }
}
#endif
