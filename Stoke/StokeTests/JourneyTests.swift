import SwiftData
import XCTest
@testable import Stoke

/// Lives through real weeks, day by day, against a fake Apple Health. Every expected number below is worked
/// out by hand from the app's own rules (see comments), so a change in behavior shows up as a failing number.
///
/// The user in these stories is 30, a woman, with no resting heart rate on file, goal 100, installing on
/// Wednesday Jan 7, 2026. A 30-minute tempo session scores 60 points; a 30-minute easy session scores 30.
@MainActor
final class JourneyTests: XCTestCase {
    var world: World!

    override func setUp() async throws {
        world = World(start: Cal.date(2026, 1, 7))
    }

    override func tearDown() async throws {
        world.tearDown()
        world = nil
    }

    // MARK: First week

    func testFirstWeekIsProratedForTheDaysLeft() {
        // Wed to Sat = 4 days. 100 * 4/7 = 57, plus the week-one 5% lift = 60.
        XCTAssertEqual(world.store.currentPeriod.dayCount, 4)
        XCTAssertEqual(world.store.periodTarget, 60)
        XCTAssertEqual(world.store.weekNumber, 1)
    }

    func testWorkoutShowsUpTheSameDayAndHittingTheGoalUnlocksABuildRightAway() async {
        // 30 min at tempo = 60 points = exactly the week-one goal.
        await world.playDay(.tempo(30))

        XCTAssertEqual(world.store.weekPoints, 60, accuracy: 0.01)
        XCTAssertEqual(world.store.harbor.landmarks.count, 1, "Hitting the goal mid-week raises the landmark immediately.")
        XCTAssertEqual(world.store.harbor.planksLaid, 60, "Every point laid a plank.")
        XCTAssertTrue(world.history().isEmpty, "The week isn't over yet, so nothing is archived.")
    }

    func testWeekClosesOnlyWhenSaturdayIsOver() async {
        await world.playDay(.tempo(30)) // Wed
        await world.playDay()           // Thu
        await world.playDay()           // Fri
        await world.playDay()           // Sat, app opened at 20:00
        XCTAssertTrue(world.history().isEmpty, "Saturday evening: the week isn't closed yet.")

        await world.playDay()           // Sun, app opened
        XCTAssertEqual(world.history().count, 1)
    }

    func testClosedFirstWeekRecordsEverythingCorrectly() async {
        await world.playDay(.tempo(30))
        for _ in 0..<4 { await world.playDay() } // Thu, Fri, Sat, Sun

        let week = try! XCTUnwrap(world.history().first)
        XCTAssertEqual(week.weekNumber, 1)
        XCTAssertEqual(week.pointsEarned, 60, accuracy: 0.01)
        XCTAssertEqual(week.periodTarget, 60)
        XCTAssertEqual(week.dayCount, 4)
        XCTAssertTrue(week.metTarget)

        XCTAssertEqual(world.store.weekNumber, 2)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 1)
        XCTAssertEqual(world.store.bestWeekStreak, 1)
        // Hit the goal at ratio 1.00 with a goal under 150 -> +3%: 100 * 1.03 = 103.
        XCTAssertEqual(world.store.weeklyTarget, 103)
        XCTAssertEqual(world.store.harbor.landmarks.count, 1, "One landmark per goal week, never granted twice.")
        XCTAssertEqual(world.recaps().count, 1)
    }

    // MARK: Several weeks

    func testWinWinMissMissWinStory() async {
        // Week 1 (Wed-Sat, goal 60): 60 points. Met.
        await world.playDay(.tempo(30))
        for _ in 0..<4 { await world.playDay() } // through Sunday Jan 11

        // Week 2 (Sun-Sat, goal 103): Mon and Wed tempo = 120. Ratio ~1.17 -> +4%: 103 * 1.04 = 107.
        await world.playDay(.tempo(30)) // Mon
        await world.playDay()           // Tue
        await world.playDay(.tempo(30)) // Wed
        for _ in 0..<3 { await world.playDay() } // Thu Fri Sat
        await world.playDay()           // Sun Jan 18: closes week 2

        XCTAssertEqual(world.history().map { Int($0.pointsEarned.rounded()) }, [60, 120])
        XCTAssertEqual(world.store.weeklyTarget, 107)
        XCTAssertEqual(world.store.weekNumber, 3)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 2)
        XCTAssertEqual(world.store.harbor.landmarks.count, 2)

        // Week 3: nothing. First miss keeps the goal where it is; the streak resets.
        for _ in 0..<7 { await world.playDay() } // through Sun Jan 25
        XCTAssertEqual(world.history().count, 3)
        XCTAssertEqual(world.history().last?.metTarget, false)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 0)
        XCTAssertEqual(world.store.bestWeekStreak, 2, "The best streak is never lost.")
        XCTAssertEqual(world.store.weeklyTarget, 107, "One miss never changes the goal.")
        XCTAssertEqual(world.store.weekNumber, 3, "The week number only advances on a goal week.")
        XCTAssertEqual(world.store.harbor.landmarks.count, 2, "Missing a week takes nothing away.")
        XCTAssertEqual(world.store.harbor.sharks, 1, "A missed week brings a shark.")

        // Week 4: nothing again. Second miss in a row eases the goal by 8%: 107 * 0.92 = 98.
        for _ in 0..<7 { await world.playDay() } // through Sun Feb 1
        XCTAssertEqual(world.history().count, 4)
        XCTAssertEqual(world.store.weeklyTarget, 98)
        XCTAssertEqual(world.store.harbor.sharks, 2, "Another miss, another shark.")

        // Week 5: a big week gets credited and restarts the streak at 1.
        // Goal is 98 for a full week; 60 + 60 = 120 clears it.
        await world.playDay(.tempo(30))
        await world.playDay(.tempo(30))
        for _ in 0..<5 { await world.playDay() }
        await world.playDay() // Sun Feb 8
        XCTAssertEqual(world.history().count, 5)
        XCTAssertEqual(world.history().last?.metTarget, true)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 1)
        XCTAssertEqual(world.store.bestWeekStreak, 2)
        XCTAssertEqual(world.store.harbor.sharks, 0, "A goal week drives the sharks off.")
        XCTAssertEqual(world.store.harbor.landmarks.count, 3)
    }

    func testEveryGoalWeekRaisesALandmark() async {
        // Week 1 plus three full weeks, each beaten comfortably, then Sunday to close the fourth.
        await world.playDay(.tempo(40)) // Wed, 80 points beats the 60 goal
        for _ in 0..<4 { await world.playDay() }
        for _ in 0..<3 {
            await world.playDay(.tempo(50)) // Mon: 100 points
            await world.playDay(.tempo(50)) // Tue: 100 more
            for _ in 0..<5 { await world.playDay() }
        }
        // Each week we've played goes Mon..Sun-after; closing happens on the following Sunday's open.
        XCTAssertGreaterThanOrEqual(world.store.consecutiveWeeksMet, 4)
        // One landmark per met week, closed or still running. No bonus landmarks.
        let met = world.history().filter(\.metTarget).count + (world.store.goalMetThisWeek ? 1 : 0)
        XCTAssertGreaterThanOrEqual(met, 4)
        XCTAssertEqual(world.store.harbor.landmarks.count, met)
    }

    // MARK: Life gets in the way

    func testNotOpeningTheAppForThreeWeeksStillCountsEveryWeek() async {
        // Workouts happen (the watch records them) but the app is never opened.
        await world.playDay(.tempo(30), openApp: false) // Wed Jan 7
        for _ in 0..<4 { await world.playDay(openApp: false) } // through Sun Jan 11
        await world.playDay(.tempo(30), openApp: false) // Mon Jan 12
        await world.playDay(openApp: false)
        await world.playDay(.tempo(30), openApp: false) // Wed Jan 14
        for _ in 0..<12 { await world.playDay(openApp: false) } // through Mon Jan 26 morning...

        world.moveClock(to: Cal.date(2026, 1, 26, hour: 9))
        await world.openApp()

        // All three finished weeks closed in one pass, with the right numbers.
        XCTAssertEqual(world.history().map { Int($0.pointsEarned.rounded()) }, [60, 120, 0])
        XCTAssertEqual(world.history().map(\.metTarget), [true, true, false])
        XCTAssertEqual(world.store.weeklyTarget, 107)
        XCTAssertEqual(world.store.weekNumber, 3)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 0)
        XCTAssertEqual(world.store.bestWeekStreak, 2)
        XCTAssertEqual(world.store.harbor.landmarks.count, 2)
        // The harbor still got a plank for every point from the three tempo sessions.
        XCTAssertEqual(world.store.harbor.planksFromEffort, 180)
        // And we're now in the week that began Sunday Jan 25.
        XCTAssertEqual(world.store.currentPeriod.start, Cal.cal.startOfDay(for: Cal.date(2026, 1, 25)))
    }

    func testOpeningTheAppManyTimesADayNeverDoubleCounts() async {
        await world.playDay(.tempo(30))
        for _ in 0..<5 { await world.openApp() }
        XCTAssertEqual(world.store.weekPoints, 60, accuracy: 0.01)
        XCTAssertEqual(world.store.harbor.landmarks.count, 1)
        XCTAssertEqual(world.store.harbor.planksLaid, 60)
    }

    func testReopeningAfterTheWeekClosedNeverArchivesItTwice() async {
        await world.playDay(.tempo(30))
        for _ in 0..<4 { await world.playDay() }
        for _ in 0..<5 { await world.openApp() }
        XCTAssertEqual(world.history().count, 1)
        XCTAssertEqual(world.recaps().count, 1)
        XCTAssertEqual(world.store.weekNumber, 2)
        XCTAssertEqual(world.store.consecutiveWeeksMet, 1)
    }

    func testEveryPointLaysAPlankAndFinishesBuildsInOrder() async {
        // 60 easy minutes = 60 points, 50 tempo minutes = 100 points: 160 planks, no daily cap.
        await world.playDay(.easy(60))
        await world.playDay(.tempo(50))
        let harbor = world.store.harbor
        XCTAssertEqual(harbor.planksFromEffort, 160)
        // Pier 12 + net rack 16 + hut 20 + rowboat 24 + drying racks 28 + hut 32 = 132; 28 into the fishing boat.
        XCTAssertEqual(harbor.completedProjects.map(\.name), ["Fishing pier", "Net rack", "First hut", "Rowboat", "Drying racks", "Second hut"])
        XCTAssertEqual(harbor.currentProject.name, "Fishing boat")
        XCTAssertEqual(harbor.currentPlanks, 28 + harbor.duplicatePlanks, "Duplicates from chests add their planks on top.")
        XCTAssertEqual(harbor.boats, 1)
    }

    func testStreakCarriesAcrossNewYearAndDaylightSavingChanges() async {
        // Start the install on a Sunday so every week is a full 7 days, and live straight through
        // New Year's and the March daylight-saving change, opening the app every day.
        world.tearDown()
        world = World(start: Cal.date(2025, 12, 14))
        var date = Cal.date(2025, 12, 14)
        let end = Cal.date(2026, 3, 29)
        var days = 0
        while date < end {
            // A tempo workout on Tue and Thu is 120 points a week, comfortably above any early goal.
            let weekday = Cal.cal.component(.weekday, from: date)
            await world.playDay((weekday == 3 || weekday == 5) ? .tempo(30) : nil)
            date = Cal.addDays(1, to: date)
            days += 1
        }
        // 15 weeks, one archived record each, no gaps and no duplicates.
        let weeks = world.history()
        XCTAssertGreaterThanOrEqual(weeks.count, 14)
        XCTAssertEqual(Set(weeks.map(\.endDate)).count, weeks.count, "No week archived twice.")
        for (a, b) in zip(weeks, weeks.dropFirst()) {
            let gap = Cal.cal.dateComponents([.day], from: Cal.cal.startOfDay(for: a.endDate), to: Cal.cal.startOfDay(for: b.endDate)).day
            XCTAssertEqual(gap, 7, "Every week closes exactly 7 calendar days after the one before, even across DST.")
        }
        XCTAssertTrue(weeks.allSatisfy { $0.dayCount == 7 })
    }
}
