import XCTest
@testable import Stoke

/// Live feedback has to stay instant after months of use, not just on day one. Limits are loose (debug build,
/// shared simulator) but well under what these cost before they were fixed.
@MainActor
final class LivePerformanceTests: XCTestCase {
    private func milliseconds(_ runs: Int = 1, _ body: () -> Void) -> Double {
        let start = DispatchTime.now().uptimeNanoseconds
        for _ in 0..<runs { body() }
        return Double(DispatchTime.now().uptimeNanoseconds - start) / 1_000_000 / Double(runs)
    }

    private func weeks(_ count: Int) -> [HarborWeek] {
        (0..<count).map { i in
            HarborWeek(points: 160, met: i % 6 != 5, key: 20_260_101 + i,
                       activity: HarborActivity(zoneMinutes: 170, intervalSessions: 3, longEasySessions: 1, strengthSessions: 2))
        }
    }

    private func harbor(_ weeks: [HarborWeek]) -> HarborState {
        HarborState.compute(closedWeeks: weeks, currentWeekPoints: 80, currentWeekMet: false, currentWeekKey: 20_270_101, founder: .fisher, playerID: "p")
    }

    func testThreeYearsOfHistoryStillDrawsQuickly() {
        let year = weeks(52), threeYears = weeks(156)
        let one = milliseconds(10) { _ = harbor(year) }
        let three = milliseconds(10) { _ = harbor(threeYears) }
        print("PERF harbor 1y=\(one)ms 3y=\(three)ms")
        XCTAssertLessThan(one, 12)
        XCTAssertLessThan(three, 45)
    }

    func testAWeekOfDenseReadingsDoesNotSlowDownTheLiveStream() {
        var now = Cal.date(2026, 1, 7, hour: 7)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("perf-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let hub = LiveHeartRateHub(storeURL: url, clock: { now })
        let start = now.addingTimeInterval(-7 * 86_400)
        for day in 0..<8 {
            for s in 0..<3600 {
                now = start.addingTimeInterval(Double(day) * 86_400 + Double(s))
                hub.ingest(bpm: 135, at: now, source: .bluetooth(name: "Polar"))
            }
        }
        XCTAssertGreaterThan(hub.samples.count, 25_000)
        var worst = 0.0
        for _ in 0..<60 {
            now = now.addingTimeInterval(1)
            worst = max(worst, milliseconds { hub.ingest(bpm: 135, at: now, source: .bluetooth(name: "Polar")) })
        }
        let read = milliseconds(20) { _ = hub.readings(from: now.addingTimeInterval(-3600), to: now) }
        print("PERF ingest worst=\(worst)ms (saves included) read an hour=\(read)ms")
        XCTAssertLessThan(worst, 30, "Saving must not block the main thread.")
        XCTAssertLessThan(read, 12)
    }

    func testAnHourLongSessionRescoresInAFractionOfASecond() async {
        let world = World(start: Cal.date(2026, 1, 7, hour: 7))
        defer { world.tearDown() }
        await world.openApp()
        let start = world.clock.now
        for s in 0..<3600 {
            world.clock.now = start.addingTimeInterval(Double(s))
            world.live.ingest(bpm: Effort.tempo, at: world.clock.now, source: .bluetooth(name: "Polar"))
        }
        let queries = world.health.queryCount
        let begun = DispatchTime.now().uptimeNanoseconds
        for _ in 0..<10 {
            world.clock.now = world.clock.now.addingTimeInterval(1)
            world.live.ingest(bpm: Effort.tempo, at: world.clock.now, source: .bluetooth(name: "Polar"))
            await world.store.refreshLive(modelContext: world.context)
        }
        let each = Double(DispatchTime.now().uptimeNanoseconds - begun) / 1_000_000 / 10
        print("PERF live tick after an hour=\(each)ms")
        XCTAssertEqual(world.health.queryCount, queries, "A live tick never asks Health.")
        XCTAssertLessThan(each, 60)
        XCTAssertEqual(world.store.todayPoints, 120, accuracy: 1)
    }
}
