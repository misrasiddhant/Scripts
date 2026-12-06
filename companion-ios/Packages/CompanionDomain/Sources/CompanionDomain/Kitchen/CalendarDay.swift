/// Named numbers for the proleptic Gregorian calendar arithmetic, so the formulas contain no bare numbers.
private enum CalendarArithmetic {
    static let monthsInYear = 12
    static let daysInWeek = 7
    static let daysPerCommonYear = 365
    static let daysPerFourYears = 1460
    static let daysPerCentury = 36524
    static let daysPerFourCenturies = 146_097
    static let daysPerFourCenturiesMinusOne = 146_096
    static let yearsPerFourCenturies = 400
    static let yearsPerFourCenturiesMinusOne = 399
    /// Days from 0000-03-01 to 1970-01-01.
    static let daysFromMarchYearZeroToEpoch = 719_468
    /// Monday is index 0, and 1970-01-01 was a Thursday, which is index 3.
    static let epochWeekdayIndex = 3
    static let marchMonthIndexOffset = 3
    static let januaryAndFebruaryShift = 9
    static let daysInFiveMonthCycle = 153
    static let monthsInFiveMonthCycle = 5
    static let cycleRoundingOffset = 2
    static let marchBasedMonthLimit = 10
}

/// A day of the week; weeks run Monday to Sunday.
public enum Weekday: Int, Sendable, Hashable, Codable, CaseIterable {
    /// The first day of the week.
    case monday = 1
    /// The second day of the week.
    case tuesday = 2
    /// The third day of the week.
    case wednesday = 3
    /// The fourth day of the week.
    case thursday = 4
    /// The fifth day of the week.
    case friday = 5
    /// The sixth day of the week.
    case saturday = 6
    /// The last day of the week.
    case sunday = 7
}

/// A calendar date without a time or time zone (proleptic Gregorian), used for the meal plan.
public struct CalendarDay: Sendable, Hashable, Codable, Comparable {
    /// The year, for example 2026.
    public let year: Int

    /// The month from 1 (January) to 12 (December).
    public let month: Int

    /// The day of the month, from 1.
    public let day: Int

    /// Creates a day, or returns nil when the month or day does not exist (for example 2025-02-29).
    public init?(year: Int, month: Int, day: Int) {
        guard month >= 1, month <= CalendarArithmetic.monthsInYear else { return nil }
        guard day >= 1, day <= CalendarDay.daysInMonth(year: year, month: month) else { return nil }
        self.year = year
        self.month = month
        self.day = day
    }

    /// Creates the day that is the given number of days after 1970-01-01 (negative values go before it).
    public init(daysSinceEpoch: Int) {
        let shifted = daysSinceEpoch + CalendarArithmetic.daysFromMarchYearZeroToEpoch
        let era = CalendarDay.floorDivide(shifted, CalendarArithmetic.daysPerFourCenturies)
        let dayOfEra = shifted - era * CalendarArithmetic.daysPerFourCenturies
        let yearOfEra =
            (dayOfEra - dayOfEra / CalendarArithmetic.daysPerFourYears
                + dayOfEra / CalendarArithmetic.daysPerCentury
                - dayOfEra / CalendarArithmetic.daysPerFourCenturiesMinusOne) / CalendarArithmetic.daysPerCommonYear
        let dayOfYear =
            dayOfEra
            - (CalendarArithmetic.daysPerCommonYear * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
        let marchBasedMonth =
            (CalendarArithmetic.monthsInFiveMonthCycle * dayOfYear + CalendarArithmetic.cycleRoundingOffset)
            / CalendarArithmetic.daysInFiveMonthCycle
        let dayOfMonth =
            dayOfYear
            - (CalendarArithmetic.daysInFiveMonthCycle * marchBasedMonth + CalendarArithmetic.cycleRoundingOffset)
            / CalendarArithmetic.monthsInFiveMonthCycle + 1
        let calendarMonth =
            marchBasedMonth < CalendarArithmetic.marchBasedMonthLimit
            ? marchBasedMonth + CalendarArithmetic.marchMonthIndexOffset
            : marchBasedMonth - CalendarArithmetic.januaryAndFebruaryShift
        let baseYear = yearOfEra + era * CalendarArithmetic.yearsPerFourCenturies
        self.year = calendarMonth <= 2 ? baseYear + 1 : baseYear
        self.month = calendarMonth
        self.day = dayOfMonth
    }

    /// Whether the year is a leap year (divisible by 4, except centuries not divisible by 400).
    public static func isLeapYear(_ year: Int) -> Bool {
        if year % 400 == 0 { return true }
        if year % 100 == 0 { return false }
        return year % 4 == 0
    }

    /// The number of days in the month; returns 0 for a month outside 1 to 12.
    public static func daysInMonth(year: Int, month: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12: return 31
        case 4, 6, 9, 11: return 30
        case 2: return isLeapYear(year) ? 29 : 28
        default: return 0
        }
    }

    /// The number of days after 1970-01-01 (negative before it).
    public var daysSinceEpoch: Int {
        let shiftedYear = month <= 2 ? year - 1 : year
        let era = CalendarDay.floorDivide(shiftedYear, CalendarArithmetic.yearsPerFourCenturies)
        let yearOfEra = shiftedYear - era * CalendarArithmetic.yearsPerFourCenturies
        let marchBasedMonth =
            month > 2
            ? month - CalendarArithmetic.marchMonthIndexOffset
            : month + CalendarArithmetic.januaryAndFebruaryShift
        let dayOfYear =
            (CalendarArithmetic.daysInFiveMonthCycle * marchBasedMonth + CalendarArithmetic.cycleRoundingOffset)
            / CalendarArithmetic.monthsInFiveMonthCycle + day - 1
        let dayOfEra =
            yearOfEra * CalendarArithmetic.daysPerCommonYear + yearOfEra / 4 - yearOfEra / 100 + dayOfYear
        return era * CalendarArithmetic.daysPerFourCenturies + dayOfEra
            - CalendarArithmetic.daysFromMarchYearZeroToEpoch
    }

    /// The day that is the given number of days later (negative goes earlier).
    public func addingDays(_ dayCount: Int) -> CalendarDay {
        CalendarDay(daysSinceEpoch: daysSinceEpoch + dayCount)
    }

    /// The day of the week.
    public var weekday: Weekday {
        let mondayBasedIndex = CalendarDay.floorModulo(
            daysSinceEpoch + CalendarArithmetic.epochWeekdayIndex, CalendarArithmetic.daysInWeek)
        return Weekday(rawValue: mondayBasedIndex + 1) ?? .monday
    }

    /// The Monday on or before this day, because weeks run Monday to Sunday.
    public var startOfWeek: CalendarDay {
        addingDays(-(weekday.rawValue - Weekday.monday.rawValue))
    }

    /// Orders days from earliest to latest.
    public static func < (lhs: CalendarDay, rhs: CalendarDay) -> Bool {
        if lhs.year != rhs.year { return lhs.year < rhs.year }
        if lhs.month != rhs.month { return lhs.month < rhs.month }
        return lhs.day < rhs.day
    }

    private static func floorDivide(_ value: Int, _ divisor: Int) -> Int {
        let quotient = value / divisor
        return (value % divisor != 0 && value < 0) ? quotient - 1 : quotient
    }

    private static func floorModulo(_ value: Int, _ divisor: Int) -> Int {
        value - floorDivide(value, divisor) * divisor
    }
}
