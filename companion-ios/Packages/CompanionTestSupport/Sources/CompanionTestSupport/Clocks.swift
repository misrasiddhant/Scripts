import CompanionDomain
import Synchronization

/// Converts an instant to local date and time for a fixed offset from UTC, with no time zone database.
private func localTime(of instant: Timestamp, utcOffsetSeconds: Int) -> LocalDateTime {
    let wholeSeconds = Int(instant.secondsSince1970.rounded(.down)) + utcOffsetSeconds
    var dayCount = wholeSeconds / PortsConstants.secondsPerDay
    var secondsInDay = wholeSeconds % PortsConstants.secondsPerDay
    if secondsInDay < 0 {
        secondsInDay += PortsConstants.secondsPerDay
        dayCount -= 1
    }
    let day = CalendarDay(daysSinceEpoch: dayCount)
    guard let value = LocalDateTime(day: day, secondsSinceMidnight: secondsInDay) else {
        preconditionFailure("Seconds in day are always within one day")
    }
    return value
}

/// The instant at the given local date and time for a fixed offset from UTC.
private func instantOf(_ local: LocalDateTime, utcOffsetSeconds: Int) -> Timestamp {
    let seconds = local.day.daysSinceEpoch * PortsConstants.secondsPerDay + local.secondsSinceMidnight
    return Timestamp(secondsSince1970: Double(seconds - utcOffsetSeconds))
}

/// A clock that always reports the same instant. For tests only.
public struct FixedClock: WallClock {
    /// The instant this clock always reports.
    public let now: Timestamp

    /// The local date and time at `now`.
    public let localDateTime: LocalDateTime

    /// Creates a clock fixed at an instant, shown in local time with the given offset from UTC (default none).
    public init(now: Timestamp, utcOffsetSeconds: Int = 0) {
        self.now = now
        self.localDateTime = localTime(of: now, utcOffsetSeconds: utcOffsetSeconds)
    }

    /// Creates a clock fixed at a local date and time, treating the offset from UTC as none.
    public init(local: LocalDateTime) {
        self.now = instantOf(local, utcOffsetSeconds: 0)
        self.localDateTime = local
    }
}

/// A clock whose time tests can set and advance; safe to share between threads. For tests only.
public final class AdjustableClock: WallClock {
    private let state: Mutex<Timestamp>
    private let utcOffsetSeconds: Int

    /// Creates a clock at an instant, with local time shown at the given offset from UTC (default none).
    public init(now: Timestamp, utcOffsetSeconds: Int = 0) {
        self.state = Mutex(now)
        self.utcOffsetSeconds = utcOffsetSeconds
    }

    /// Creates a clock at a local date and time, with no offset from UTC.
    public convenience init(local: LocalDateTime) {
        self.init(now: instantOf(local, utcOffsetSeconds: 0), utcOffsetSeconds: 0)
    }

    /// The current instant.
    public var now: Timestamp {
        state.withLock { current in current }
    }

    /// The current local date and time.
    public var localDateTime: LocalDateTime {
        let current = now
        return localTime(of: current, utcOffsetSeconds: utcOffsetSeconds)
    }

    /// Jumps the clock to an instant.
    public func set(to newTime: Timestamp) {
        state.withLock { current in current = newTime }
    }

    /// Moves the clock forward by a number of seconds (negative moves it back).
    public func advance(bySeconds seconds: Double) {
        state.withLock { current in
            current = Timestamp(secondsSince1970: current.secondsSince1970 + seconds)
        }
    }
}
