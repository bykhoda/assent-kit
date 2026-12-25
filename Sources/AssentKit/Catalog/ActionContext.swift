/// What a tool call needs besides its arguments: who asks the person, how, and what the model has read.
public struct ActionContext: Sendable {
    public let gate: AssentGate
    public let channel: ApprovalChannel
    public let tracker: UntrustedContentTracker

    public init(gate: AssentGate, channel: ApprovalChannel, tracker: UntrustedContentTracker = UntrustedContentTracker()) {
        self.gate = gate
        self.channel = channel
        self.tracker = tracker
    }
}
