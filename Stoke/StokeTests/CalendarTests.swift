import XCTest
@testable import Stoke

final class WeekPeriodTests: XCTestCase {
    private func period(installedOn day: Int, now: Date? = nil) -> WeekPeriod {
        let installed = Cal.date(2026, 1, day)
        return WeekPeriod.current(onboardingDate: installed, now: now ?? installed)
    }

    func testFirstWeekLengthForEveryInstallDay() {
        // Jan 4 2026 is a Sunday.
        let expected = [4: 7, 5: 6, 6: 5, 7: 4, 8: 3, 9: 2, 10: 1]
        for (day, days) in expected {
            XCTAssertEqual(period(installedOn: day).dayCount, days, "Installed on Jan \(day)")
        }
    }

    func testFirstWeekAlwaysEndsOnSaturday() {
        for day in 4...10 {
            let p = period(installedOn: day)
            XCTAssertEqual(Cal.cal.component(.weekday, from: p.end), 7, "Jan \(day)")
        }
    }

    func testFirstWeekGoalIsProrated() {
        // Goal 100: install Sunday = 7 days, Wednesday = 4 days, Saturday = 1 day but never less than half a goal. Week one adds a 5% lift.
        XCTAssertEqual(ProgramStore.periodTarget(for: period(installedOn: 4), weeklyTarget: 100, week: 1), 105)
        XCTAssertEqual(ProgramStore.periodTarget(for: period(installedOn: 7), weeklyTarget: 100, week: 1), 60)
        XCTAssertEqual(ProgramStore.periodTarget(for: period(installedOn: 10), weeklyTarget: 100, week: 1), 53)
        XCTAssertEqual(ProgramStore.periodTarget(for: period(installedOn: 10), weeklyTarget: 100, week: 1, shortWeekFloor: false), 15, "Installs from before keep the goal they were shown.")
        XCTAssertEqual(ProgramStore.periodTarget(for: period(installedOn: 7), weeklyTarget: 100, week: 2), 57)
    }

    func testEveryDayForTwoYearsFallsInASundayToSaturdayWeekContainingIt() {
        let installed = Cal.date(2026, 1, 7)
        var now = Cal.date(2026, 1, 7, hour: 12)
        for _ in 0..<800 {
            let p = WeekPeriod.current(onboardingDate: installed, now: now)
            XCTAssertTrue(p.contains(now), "\(now) not inside its own week")
            XCTAssertEqual(Cal.cal.component(.weekday, from: p.end), 7)
            if !p.isFirstPartialWeek || p.dayCount == 7 {
                XCTAssertEqual(Cal.cal.component(.weekday, from: p.start), 1)
                XCTAssertEqual(p.dayCount, 7)
            }
            XCTAssertEqual(p.datesInPeriod().count, p.dayCount)
            now = Cal.addDays(1, to: now)
        }
    }

    func testNextWeekStartsTheMomentSaturdayEnds() {
        let installed = Cal.date(2026, 1, 7)
        let sat = WeekPeriod.current(onboardingDate: installed, now: Cal.date(2026, 1, 10, hour: 23, minute: 59))
        let sun = WeekPeriod.current(onboardingDate: installed, now: Cal.date(2026, 1, 11, hour: 0, minute: 1))
        XCTAssertEqual(sat.dayCount, 4)
        XCTAssertEqual(sun.dayCount, 7)
        XCTAssertEqual(Cal.cal.startOfDay(for: sun.start), Cal.cal.startOfDay(for: Cal.date(2026, 1, 11)))
    }
}
