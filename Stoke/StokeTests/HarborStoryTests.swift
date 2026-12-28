import XCTest
@testable import Stoke

/// The island's story, its named people and the day streak.
final class HarborStoryTests: XCTestCase {
    private func island(_ count: Int, founder: HarborFounder? = .fisher) -> HarborState {
        let weeks = (0..<count).map { HarborWeek(points: 165, met: true, key: $0 + 1, target: 150) }
        return HarborState.compute(closedWeeks: weeks, currentWeekPoints: 20, currentWeekMet: false, currentWeekKey: count + 1, founder: founder, playerID: "p", currentWeekTarget: 150)
    }

    func testEveryStageHasAStoryAndSomethingComingUp() {
        for count in [0, 1, 4, 12, 40] {
            let state = island(count)
            XCTAssertFalse(state.story.line.isEmpty)
            XCTAssertFalse(state.story.speaker.isEmpty)
            let next = state.upcoming()
            XCTAssertEqual(next.map(\.index), (1...3).map { state.currentProject.index + $0 })
            for (i, worker) in HarborLayout.make(state).workers.enumerated() {
                XCTAssertEqual(state.label(forWorker: i, worker).title, HarborFolk.name(i))
            }
        }
    }

    func testEachHomeHasItsOwnPeople() {
        let state = island(12)
        let homes = state.completedProjects.filter(\.isHome)
        XCTAssertFalse(homes.isEmpty)
        let people = homes.flatMap(state.residents(of:))
        XCTAssertEqual(people.count, homes.count * 2)
        XCTAssertEqual(Set(people).count, people.count)
        XCTAssertFalse(people.contains(HarborFolk.founder))
    }

    func testNamesStayDistinct() {
        let names = (0..<200).map(HarborFolk.name)
        XCTAssertEqual(Set(names).count, names.count)
    }

    func testARestDayKeepsTheStreak() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let today = calendar.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: 12))!
        func streak(_ back: [Int]) -> DayStreak {
            let days = Set(back.map { HarborWeek.key(for: calendar.date(byAdding: .day, value: -$0, to: today)!, calendar: calendar) })
            return DayStreak.count(activeDays: days, today: today, calendar: calendar)
        }
        XCTAssertEqual(streak([]), DayStreak())
        XCTAssertEqual(streak([0]), DayStreak(days: 1, doneToday: true))
        XCTAssertEqual(streak([0, 1, 3, 4]).days, 4)
        XCTAssertEqual(streak([0, 3]).days, 1)
        XCTAssertEqual(streak([1, 2]), DayStreak(days: 2))
        XCTAssertEqual(streak([2, 3]), DayStreak(days: 2, needsToday: true))
        XCTAssertEqual(streak([3, 4]).days, 0)
    }
}
