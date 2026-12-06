/// Named numbers for the ports, so no time rule uses a bare number.
public enum PortsConstants {
    /// Seconds in one minute.
    public static let secondsPerMinute: Int = 60

    /// Minutes in one hour.
    public static let minutesPerHour: Int = 60

    /// Hours in one day.
    public static let hoursPerDay: Int = 24

    /// Seconds in one hour.
    public static let secondsPerHour: Int = 3600

    /// Seconds in one day (no daylight saving shifts exist in local clock time).
    public static let secondsPerDay: Int = 86_400

    /// The local hour of day (9 pm) from which a planned dinner counts as cooked.
    public static let cookedDinnerHourOfDay: Int = 21
}
