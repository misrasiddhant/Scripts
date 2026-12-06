/// An instant in time, as seconds since 1 January 1970 UTC, because Foundation's `Date` is not allowed in the domain.
public struct Timestamp: Sendable, Hashable, Codable, Comparable {
    /// Seconds since 1 January 1970 UTC.
    public let secondsSince1970: Double

    /// Creates a timestamp from seconds since 1 January 1970 UTC.
    public init(secondsSince1970: Double) {
        self.secondsSince1970 = secondsSince1970
    }

    /// Orders timestamps from earliest to latest.
    public static func < (lhs: Timestamp, rhs: Timestamp) -> Bool {
        lhs.secondsSince1970 < rhs.secondsSince1970
    }
}
