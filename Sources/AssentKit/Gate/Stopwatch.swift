struct Stopwatch: Sendable {
    let elapsed: @Sendable () -> Duration
    let sleep: @Sendable (Duration) async throws -> Void

    static func started(on clock: some Clock<Duration>) -> Self {
        let start = clock.now
        return Self {
            start.duration(to: clock.now)
        } sleep: { duration in
            try await clock.sleep(until: start.advanced(by: duration), tolerance: nil)
        }
    }
}
