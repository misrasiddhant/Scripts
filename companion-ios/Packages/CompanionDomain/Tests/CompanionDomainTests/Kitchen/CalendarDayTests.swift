@testable import CompanionDomain
import Testing

@Suite("CalendarDay")
struct CalendarDayTests {
    private func day(_ year: Int, _ month: Int, _ day: Int) -> CalendarDay {
        guard let value = CalendarDay(year: year, month: month, day: day) else {
            preconditionFailure("Invalid test date")
        }
        return value
    }

    @Test("The epoch day 1970-01-01 is day zero and a Thursday")
    func epoch() {
        #expect(day(1970, 1, 1).daysSinceEpoch == 0)
        #expect(day(1970, 1, 1).weekday == .thursday)
    }

    @Test("2024-02-29 is a Thursday")
    func leapDayWeekday() {
        #expect(day(2024, 2, 29).weekday == .thursday)
    }

    @Test("2026-12-06 is a Sunday")
    func sundayWeekday() {
        #expect(day(2026, 12, 6).weekday == .sunday)
    }

    @Test("Adding one day to a Sunday gives the next Monday")
    func sundayPlusOne() {
        let next = day(2026, 12, 6).addingDays(1)
        #expect(next == day(2026, 12, 7))
        #expect(next.weekday == .monday)
    }

    @Test("Adding one day at the end of January goes to 1 February")
    func monthBoundary() {
        #expect(day(2026, 1, 31).addingDays(1) == day(2026, 2, 1))
    }

    @Test("Adding one day on 31 December goes to 1 January of the next year")
    func yearBoundary() {
        #expect(day(2026, 12, 31).addingDays(1) == day(2027, 1, 1))
    }

    @Test("Adding one day after 28 February goes to 29 February in a leap year")
    func leapYearFebruary() {
        #expect(day(2024, 2, 28).addingDays(1) == day(2024, 2, 29))
        #expect(day(2024, 2, 29).addingDays(1) == day(2024, 3, 1))
    }

    @Test("Adding one day after 28 February goes to 1 March in a common year")
    func commonYearFebruary() {
        #expect(day(2025, 2, 28).addingDays(1) == day(2025, 3, 1))
    }

    @Test("Subtracting one day on 1 March of a leap year gives 29 February")
    func subtractingAcrossLeapDay() {
        #expect(day(2024, 3, 1).addingDays(-1) == day(2024, 2, 29))
    }

    @Test("Adding 366 days from 2024-02-29 gives 2025-03-01")
    func longAddition() {
        #expect(day(2024, 2, 29).addingDays(366) == day(2025, 3, 1))
    }

    @Test("Century years are leap only when divisible by 400")
    func centuryLeapYears() {
        #expect(CalendarDay.isLeapYear(2000))
        #expect(!CalendarDay.isLeapYear(1900))
        #expect(!CalendarDay.isLeapYear(2100))
        #expect(CalendarDay.isLeapYear(2024))
    }

    @Test("A day that does not exist cannot be created")
    func invalidDays() {
        #expect(CalendarDay(year: 2025, month: 2, day: 29) == nil)
        #expect(CalendarDay(year: 2025, month: 13, day: 1) == nil)
        #expect(CalendarDay(year: 2025, month: 4, day: 31) == nil)
        #expect(CalendarDay(year: 2025, month: 1, day: 0) == nil)
    }

    @Test("Days before the epoch convert and round trip")
    func beforeEpoch() {
        #expect(day(1969, 12, 31).daysSinceEpoch == -1)
        #expect(CalendarDay(daysSinceEpoch: -1) == day(1969, 12, 31))
        #expect(day(1969, 12, 31).weekday == .wednesday)
    }

    @Test("Every day in a leap year round trips through its day count")
    func roundTrip() {
        var current = day(2024, 1, 1)
        for _ in 0..<366 {
            #expect(CalendarDay(daysSinceEpoch: current.daysSinceEpoch) == current)
            current = current.addingDays(1)
        }
        #expect(current == day(2025, 1, 1))
    }

    @Test("Days order by year, then month, then day")
    func ordering() {
        #expect(day(2026, 12, 31) < day(2027, 1, 1))
        #expect(day(2026, 1, 31) < day(2026, 2, 1))
        #expect(day(2026, 5, 1) < day(2026, 5, 2))
        #expect(!(day(2026, 5, 2) < day(2026, 5, 2)))
    }

    @Test("The start of the week for a Sunday is the Monday six days earlier")
    func startOfWeekFromSunday() {
        #expect(day(2026, 12, 6).startOfWeek == day(2026, 11, 30))
    }

    @Test("The start of a week is its own Monday")
    func startOfWeekFromMonday() {
        #expect(day(2026, 12, 7).startOfWeek == day(2026, 12, 7))
    }

    @Test("The start of the week can fall in the previous year")
    func startOfWeekAcrossYear() {
        #expect(day(2027, 1, 1).weekday == .friday)
        #expect(day(2027, 1, 1).startOfWeek == day(2026, 12, 28))
    }

    @Test("Every day of one week shares the same start of week")
    func weekIsMondayToSunday() {
        let monday = day(2026, 12, 7)
        for offset in 0..<7 {
            #expect(monday.addingDays(offset).startOfWeek == monday)
        }
        #expect(monday.addingDays(7).startOfWeek == monday.addingDays(7))
    }
}
