/// A source of the current time. Named `WallClock` because `Clock` is a Swift standard library protocol.
///
/// Reads are synchronous so rules can ask for the time without `await`. Production code wraps the system clock;
/// tests use the fixed and adjustable clocks from CompanionTestSupport.
public protocol WallClock: Sendable {
    /// The current instant.
    var now: Timestamp { get }

    /// The current local date and time of day.
    var localDateTime: LocalDateTime { get }
}

extension WallClock {
    /// Whether local time has reached the given hour on the given day, for example the 9 pm cooked rule.
    public func hasReached(hourOfDay: Int, on day: CalendarDay) -> Bool {
        localDateTime.hasReached(hourOfDay: hourOfDay, on: day)
    }

    /// Whether local time has reached the cooked-dinner hour (9 pm) on the given day.
    public func hasReachedCookedDinnerHour(on day: CalendarDay) -> Bool {
        hasReached(hourOfDay: PortsConstants.cookedDinnerHourOfDay, on: day)
    }
}
