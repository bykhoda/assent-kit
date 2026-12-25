import AssentKit

extension ActionCatalog {
    /// The same tools as in `AppleAssistant`, for models that take JSON.
    static func bank(_ bank: any Bank) -> Self {
        var catalog = Self()
        catalog.add(
            TransferAction(bank: bank),
            description: ToolDescriptions.transfer,
            parameters: .object([
                .init("recipient", .string(description: "Name of the contact as the person said it, or an account number")),
                .init("amount", .integer(description: "Amount in tenge")),
                .init("note", .string(description: "Message for the recipient, if the person asked for one"), isRequired: false),
            ]),
            report: \.text
        )
        catalog.add(
            BlockCardAction(bank: bank),
            description: ToolDescriptions.blockCard,
            parameters: .object([
                .init("lastDigits", .string(description: "Last four digits, if the person named them"), isRequired: false),
            ])
        ) { $0 }
        let operations = OperationsTool(bank: bank)
        catalog.addReader(
            ToolDefinition(
                name: "list_operations",
                description: OperationsTool.description,
                parameters: .object([.init("limit", .integer(description: "How many operations to return, up to 50"))])
            ),
            read: operations.call(arguments:)
        )
        return catalog
    }
}
