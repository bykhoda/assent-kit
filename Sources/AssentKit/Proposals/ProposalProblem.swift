/// A reason a proposal cannot be planned that the model may see and correct, such as an unknown recipient.
///
/// Every other error thrown while planning is kept from the model.
public struct ProposalProblem: Error, Hashable {
    public let message: DisplayText

    public init(_ message: DisplayText) {
        self.message = message
    }
}
