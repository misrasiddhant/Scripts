/// A local calendar day and the time of day on it, with no time zone, so clock rules are testable without zones.
public struct LocalDateTime: Sendable, Hashable, Codable, Comparable {
    /// The local calendar day.
    public let day: CalendarDay

    /// Seconds since local midnight, from 0 up to but not including 86,400.
    public let secondsSinceMidnight: Int

    /// Creates a local date and time, or returns nil when the seconds are outside one day.
    public init?(day: CalendarDay, secondsSinceMidnight: Int) {
        guard secondsSinceMidnight >= 0, secondsSinceMidnight < PortsConstants.secondsPerDay else { return nil }
        self.day = day
        self.secondsSinceMidnight = secondsSinceMidnight
    }

    /// Creates a local date and time from clock parts, or returns nil when an hour, minute or second is out of range.
    public init?(day: CalendarDay, hour: Int, minute: Int, second: Int) {
        guard hour >= 0, hour < PortsConstants.hoursPerDay else { return nil }
        guard minute >= 0, minute < PortsConstants.minutesPerHour else { return nil }
        guard second >= 0, second < PortsConstants.secondsPerMinute else { return nil }
        let seconds =
            hour * PortsConstants.secondsPerHour + minute * PortsConstants.secondsPerMinute + second
        self.init(day: day, secondsSinceMidnight: seconds)
    }

    /// The hour of the day, from 0 to 23.
    public var hour: Int {
        secondsSinceMidnight / PortsConstants.secondsPerHour
    }

    /// The minute within the hour, from 0 to 59.
    public var minute: Int {
        (secondsSinceMidnight % PortsConstants.secondsPerHour) / PortsConstants.secondsPerMinute
    }

    /// The second within the minute, from 0 to 59.
    public var second: Int {
        secondsSinceMidnight % PortsConstants.secondsPerMinute
    }

    /// Whether local time has reached the given hour on the given day: true at exactly that hour (for example
    /// 21:00:00), and true on any later day, so a clock past midnight still counts the evening as reached.
    public func hasReached(hourOfDay: Int, on targetDay: CalendarDay) -> Bool {
        if day > targetDay { return true }
        if day < targetDay { return false }
        return secondsSinceMidnight >= hourOfDay * PortsConstants.secondsPerHour
    }

    /// Orders local times from earliest to latest: by day first, then by time of day.
    public static func < (lhs: LocalDateTime, rhs: LocalDateTime) -> Bool {
        if lhs.day != rhs.day { return lhs.day < rhs.day }
        return lhs.secondsSinceMidnight < rhs.secondsSinceMidnight
    }
}
