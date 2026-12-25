/// Limits that keep a person's "yes" meaningful.
public struct GateLimits: Hashable, Sendable {
    public static let standard = Self()

    /// How long a review stays valid, from the moment it is shown to the moment it is carried out.
    public let reviewLifetime: Duration

    /// How many times in a row a person may decline before the gate stops asking.
    public let declinesBeforePause: Int

    public init(reviewLifetime: Duration = .seconds(120), declinesBeforePause: Int = 3) {
        precondition(reviewLifetime > .zero, "A review needs time to be read")
        precondition(declinesBeforePause > 0, "The gate has to ask at least once")
        self.reviewLifetime = reviewLifetime
        self.declinesBeforePause = declinesBeforePause
    }
}
