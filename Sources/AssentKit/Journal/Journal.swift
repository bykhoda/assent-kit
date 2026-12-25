/// Keeps a record of what was proposed, what the person was shown and what they answered.
///
/// An approval is recorded before the action starts. If recording throws, the action is not carried out.
public protocol Journal: Sendable {
    func record(_ entry: JournalEntry) async throws
}
