public enum ChatError: Error, Hashable {
    /// The assistant is still working on the previous message.
    case busy
    /// The server answered with this HTTP status.
    case status(Int)
    case malformedReply
    /// The model kept calling tools without answering.
    case tooManySteps
}
