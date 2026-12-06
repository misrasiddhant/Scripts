import CompanionDomain
@testable import CompanionTestSupport
import Testing

@Suite("Test clocks")
struct ClockTests {
    private let monday = KitchenBuilders.day(2026, 3, 2)
    private let tuesday = KitchenBuilders.day(2026, 3, 3)

    @Test("A fixed clock always reports the same instant and local time")
    func fixedClockIsFixed() {
        let local = KitchenBuilders.localTime(monday, hour: 8, minute: 30)
        let clock = FixedClock(local: local)
        #expect(clock.localDateTime == local)
        #expect(clock.now == clock.now)
    }

    @Test("A fixed clock made from an instant shows the matching local day and time")
    func fixedClockFromInstant() {
        let clock = FixedClock(now: Timestamp(secondsSince1970: 86_400 + 3_661))
        #expect(clock.localDateTime.day == CalendarDay(daysSinceEpoch: 1))
        #expect(clock.localDateTime.hour == 1)
        #expect(clock.localDateTime.minute == 1)
        #expect(clock.localDateTime.second == 1)
    }

    @Test("A clock before 1970 still shows a valid local time")
    func beforeTheEpoch() {
        let clock = FixedClock(now: Timestamp(secondsSince1970: -1))
        #expect(clock.localDateTime.day == CalendarDay(daysSinceEpoch: -1))
        #expect(clock.localDateTime.secondsSinceMidnight == 86_399)
    }

    @Test("A UTC offset moves local time but not the instant")
    func utcOffset() {
        let clock = FixedClock(now: Timestamp(secondsSince1970: 0), utcOffsetSeconds: -3_600)
        #expect(clock.localDateTime.day == CalendarDay(daysSinceEpoch: -1))
        #expect(clock.localDateTime.hour == 23)
        #expect(clock.now == Timestamp(secondsSince1970: 0))
    }

    @Test("An adjustable clock advances by the given seconds")
    func advancing() {
        let clock = AdjustableClock(local: KitchenBuilders.localTime(monday, hour: 20, minute: 59, second: 59))
        #expect(!clock.hasReachedCookedDinnerHour(on: monday))
        clock.advance(bySeconds: 1)
        #expect(clock.localDateTime == KitchenBuilders.localTime(monday, hour: 21))
        #expect(clock.hasReachedCookedDinnerHour(on: monday))
    }

    @Test("An adjustable clock can be set to a new instant")
    func setting() {
        let clock = AdjustableClock(now: Timestamp(secondsSince1970: 10))
        clock.set(to: Timestamp(secondsSince1970: 500))
        #expect(clock.now == Timestamp(secondsSince1970: 500))
    }

    @Test("Advancing across midnight keeps the previous evening reached")
    func acrossMidnight() {
        let clock = AdjustableClock(local: KitchenBuilders.localTime(monday, hour: 23, minute: 59, second: 30))
        clock.advance(bySeconds: 60)
        #expect(clock.localDateTime.day == tuesday)
        #expect(clock.localDateTime.secondsSinceMidnight == 30)
        #expect(clock.hasReachedCookedDinnerHour(on: monday))
        #expect(!clock.hasReachedCookedDinnerHour(on: tuesday))
    }

    @Test("A clock at exactly 21:00:00 has reached the cooked dinner hour")
    func exactlyNinePM() {
        let clock = FixedClock(local: KitchenBuilders.localTime(monday, hour: 21))
        #expect(clock.hasReached(hourOfDay: PortsConstants.cookedDinnerHourOfDay, on: monday))
    }

    @Test("A clock can be shared across tasks while it is advanced")
    func concurrentAdvance() async {
        let clock = AdjustableClock(now: Timestamp(secondsSince1970: 0))
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<100 {
                group.addTask { clock.advance(bySeconds: 1) }
            }
        }
        #expect(clock.now == Timestamp(secondsSince1970: 100))
    }
}
