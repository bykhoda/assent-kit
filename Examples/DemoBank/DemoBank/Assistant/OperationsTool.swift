import FoundationModels

struct OperationsTool: Tool {
    @Generable
    struct Arguments: Codable {
        @Guide(description: "How many operations to return", .range(1...50))
        var limit: Int
    }

    static let name = "list_operations"
    static let description = "Lists the latest operations of the account, newest first"

    let bank: any Bank

    var name: String {
        Self.name
    }

    var description: String {
        Self.description
    }

    func call(arguments: Arguments) async throws -> String {
        OperationsReport(operations: Array(try await bank.operations().prefix(arguments.limit))).text
    }
}
