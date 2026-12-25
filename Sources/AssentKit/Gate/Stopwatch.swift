struct Stopwatch: Sendable {
    let elapsed: @Sendable () -> Duration

    static func started(on clock: some Clock<Duration>) -> Self {
        let start = clock.now
        return Self { start.duration(to: clock.now) }
    }
}
