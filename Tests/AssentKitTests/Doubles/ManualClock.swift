import Foundation

final class ManualClock: Clock, @unchecked Sendable {
    struct Instant: InstantProtocol {
        var offset: Duration = .zero

        func advanced(by duration: Duration) -> Self {
            Self(offset: offset + duration)
        }

        func duration(to other: Self) -> Duration {
            other.offset - offset
        }

        static func < (lhs: Self, rhs: Self) -> Bool {
            lhs.offset < rhs.offset
        }
    }

    private let lock = NSLock()
    private var instant = Instant()

    let minimumResolution: Duration = .zero

    var now: Instant {
        lock.withLock { instant }
    }

    func advance(by duration: Duration) {
        lock.withLock { instant = instant.advanced(by: duration) }
    }

    /// Wakes after the deadline and not at it, so that a test of the exact moment has one outcome.
    func sleep(until deadline: Instant, tolerance: Duration?) async throws {
        while now <= deadline {
            try Task.checkCancellation()
            await Task.yield()
        }
    }
}
