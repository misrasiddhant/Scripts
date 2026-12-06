@testable import CompanionDomain
import Testing

@Suite("LocalDateTime")
struct LocalDateTimeTests {
    private func day(_ year: Int, _ month: Int, _ day: Int) -> CalendarDay {
        guard let value = CalendarDay(year: year, month: month, day: day) else {
            preconditionFailure("Invalid test date")
        }
        return value
    }

    private func time(_ day: CalendarDay, _ hour: Int, _ minute: Int, _ second: Int) -> LocalDateTime {
        guard let value = LocalDateTime(day: day, hour: hour, minute: minute, second: second) else {
            preconditionFailure("Invalid test time")
        }
        return value
    }

    @Test("The cooked dinner hour is 9 pm")
    func cookedDinnerHour() {
        #expect(PortsConstants.cookedDinnerHourOfDay == 21)
    }

    @Test("Clock parts are stored as seconds since midnight and read back")
    func parts() {
        let value = time(day(2026, 3, 1), 21, 5, 9)
        #expect(value.secondsSinceMidnight == 75_909)
        #expect(value.hour == 21)
        #expect(value.minute == 5)
        #expect(value.second == 9)
    }

    @Test("Seconds outside one day are rejected")
    func rangeChecks() {
        let today = day(2026, 3, 1)
        #expect(LocalDateTime(day: today, secondsSinceMidnight: -1) == nil)
        #expect(LocalDateTime(day: today, secondsSinceMidnight: 86_400) == nil)
        #expect(LocalDateTime(day: today, hour: 24, minute: 0, second: 0) == nil)
        #expect(LocalDateTime(day: today, hour: 0, minute: 60, second: 0) == nil)
        #expect(LocalDateTime(day: today, hour: 0, minute: 0, second: 60) == nil)
        #expect(LocalDateTime(day: today, secondsSinceMidnight: 0) != nil)
        #expect(LocalDateTime(day: today, secondsSinceMidnight: 86_399) != nil)
    }

    @Test("An earlier day orders before a later time on a later day")
    func ordersByDayFirst() {
        let lateMonday = time(day(2026, 3, 2), 23, 59, 59)
        let earlyTuesday = time(day(2026, 3, 3), 0, 0, 0)
        #expect(lateMonday < earlyTuesday)
        #expect(!(earlyTuesday < lateMonday))
    }

    @Test("On the same day the earlier time of day orders first")
    func ordersByTimeWithinDay() {
        let today = day(2026, 3, 2)
        #expect(time(today, 8, 0, 0) < time(today, 8, 0, 1))
        #expect(time(today, 8, 0, 0) == time(today, 8, 0, 0))
    }

    @Test("Hour 21 is not reached at 20:59:59 but is reached at exactly 21:00:00")
    func reachedAtExactlyNinePM() {
        let today = day(2026, 3, 2)
        #expect(!time(today, 20, 59, 59).hasReached(hourOfDay: 21, on: today))
        #expect(time(today, 21, 0, 0).hasReached(hourOfDay: 21, on: today))
        #expect(time(today, 23, 59, 59).hasReached(hourOfDay: 21, on: today))
    }

    @Test("A time after midnight has reached the previous day's 9 pm")
    func reachedAcrossMidnight() {
        let monday = day(2026, 3, 2)
        let tuesday = day(2026, 3, 3)
        #expect(time(tuesday, 0, 0, 1).hasReached(hourOfDay: 21, on: monday))
    }

    @Test("An earlier day has not reached a later day's 9 pm")
    func notReachedBeforeTheDay() {
        let monday = day(2026, 3, 2)
        let tuesday = day(2026, 3, 3)
        #expect(!time(monday, 23, 59, 59).hasReached(hourOfDay: 21, on: tuesday))
    }
}
