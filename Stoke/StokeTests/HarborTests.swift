import simd
import XCTest
@testable import Stoke

/// The harbor economy and layout as pure functions: same history in, same harbor out.
final class HarborTests: XCTestCase {
    private func harbor(_ weeks: [HarborWeek], current: Double = 0, met: Bool = false, unclosed: Double = 0) -> HarborState {
        HarborState.compute(closedWeeks: weeks, unclosedPoints: unclosed, currentWeekPoints: current, currentWeekMet: met)
    }

    // MARK: Planks and builds

    func testANewHarborStartsOnThePier() {
        let h = harbor([])
        XCTAssertEqual(h.planksLaid, 0)
        XCTAssertEqual(h.currentProject.name, "Fishing pier")
        XCTAssertEqual(h.planksToGo, 12)
        XCTAssertEqual(h.villagers, HarborState.villagersAtStart)
        XCTAssertEqual(h.sharks, 0)
        XCTAssertTrue(h.landmarks.isEmpty)
    }

    func testEveryPointIsOnePlankAndTheFractionShowsTheNextOne() {
        let h = harbor([], current: 7.4)
        XCTAssertEqual(h.planksLaid, 7)
        XCTAssertEqual(h.nextPlankFraction, 0.4, accuracy: 0.0001)
        XCTAssertEqual(h.currentPlanks, 7)
        XCTAssertEqual(h.projectFraction, 7.0 / 12.0, accuracy: 0.0001)
    }

    func testFloatingPointNoiseStillLaysTheLastPlank() {
        XCTAssertEqual(harbor([], current: 11.999999999999).planksLaid, 12)
        XCTAssertEqual(harbor([], current: 12).completedProjects.count, 1)
    }

    func testBuildsFinishInOrderAndCarryLeftoverPlanks() {
        let h = harbor([], current: 12 + 16 + 5)
        XCTAssertEqual(h.completedProjects.map(\.kind), [.pier, .netRack])
        XCTAssertEqual(h.currentProject.kind, .hut)
        XCTAssertEqual(h.currentPlanks, 5)
    }

    func testTheBuildListNeverRunsOut() {
        for index in 0..<200 {
            let project = HarborState.project(at: index)
            XCTAssertEqual(project.index, index)
            XCTAssertGreaterThan(project.planks, 0)
        }
        XCTAssertNotEqual(HarborState.project(at: 11).name, HarborState.project(at: 14).name, "Later builds are numbered so each has a name.")
        XCTAssertEqual(harbor([], current: 10_000).completedProjects.count, HarborState.projectsCompleted(planks: 10_000))
    }

    func testHutsBringVillagersAndBoatsAreCounted() {
        // Through the rowboat: pier, net rack, first hut, rowboat = 72 planks.
        let h = harbor([], current: 72)
        XCTAssertEqual(h.homes, 1)
        XCTAssertEqual(h.boats, 1)
        XCTAssertEqual(h.villagers, HarborState.villagersAtStart + 2)
    }

    func testPointsFromAWeekStillWaitingToCloseLayPlanksButDecideNothing() {
        let h = harbor([], current: 10, unclosed: 70)
        XCTAssertEqual(h.planksLaid, 80)
        XCTAssertEqual(h.sharks, 0)
        XCTAssertTrue(h.landmarks.isEmpty)
    }

    // MARK: Landmarks and sharks

    func testEachGoalWeekRaisesTheNextLandmark() {
        let weeks = [HarborWeek(points: 60, met: true), HarborWeek(points: 110, met: true)]
        let h = harbor(weeks, current: 120, met: true)
        XCTAssertEqual(h.landmarks.map(\.name), ["Lighthouse", "Watchtower", "Boatyard"])
        XCTAssertTrue(h.thisWeekLandmarkBuilt)
        XCTAssertEqual(h.nextLandmark.name, "Market hall")
    }

    func testLandmarksNeverRunOutAndAreAllNamed() {
        let names = (0..<30).map { HarborState.landmark(at: $0).name }
        XCTAssertEqual(Set(names).count, names.count)
    }

    func testMissedWeeksBringSharksUpToThreeAndAGoalWeekClearsThem() {
        let missed = HarborWeek(points: 20, met: false)
        XCTAssertEqual(harbor([missed]).sharks, 1)
        XCTAssertEqual(harbor([missed, missed]).sharks, 2)
        XCTAssertEqual(harbor(Array(repeating: missed, count: 6)).sharks, HarborState.maxSharks)
        XCTAssertEqual(harbor([missed, missed, HarborWeek(points: 100, met: true)]).sharks, 0)
        XCTAssertEqual(harbor([missed, missed], current: 100, met: true).sharks, 0, "Meeting this week's goal drives them off right away.")
    }

    func testSharksHalveTheCatch() {
        XCTAssertEqual(HarborState.fishRate(boats: 0, sharks: 0), 1)
        XCTAssertEqual(HarborState.fishRate(boats: 0, sharks: 2), 0.5)
        XCTAssertEqual(HarborState.fishRate(boats: 2, sharks: 0), 1.5)
        XCTAssertEqual(HarborState.fishRate(boats: 2, sharks: 1), 0.75)

        let calm = harbor([HarborWeek(points: 50, met: true)], current: 40)
        let raided = harbor([HarborWeek(points: 50, met: false)], current: 40)
        XCTAssertLessThan(raided.fish, calm.fish)
    }

    func testFishNeverGoesNegative() {
        let lean = Array(repeating: HarborWeek(points: 0, met: false), count: 20)
        XCTAssertGreaterThanOrEqual(harbor(lean).fish, 0)
    }

    func testTheSameHistoryAlwaysBuildsTheSameHarbor() {
        var rng = SeededRNG(seed: 99)
        let weeks = (0..<60).map { _ in
            HarborWeek(points: Double(Int.random(in: 0...220, using: &rng)), met: Bool.random(using: &rng))
        }
        XCTAssertEqual(harbor(weeks, current: 33), harbor(weeks, current: 33))
        XCTAssertEqual(HarborLayout.make(harbor(weeks, current: 33)), HarborLayout.make(harbor(weeks, current: 33)))
    }

    func testMorePointsNeverShrinkTheHarbor() {
        var previous = harbor([])
        for points in stride(from: 0.0, through: 900, by: 7.5) {
            let next = harbor([], current: points)
            XCTAssertGreaterThanOrEqual(next.planksLaid, previous.planksLaid)
            XCTAssertGreaterThanOrEqual(next.completedProjects.count, previous.completedProjects.count)
            XCTAssertGreaterThanOrEqual(next.fish, previous.fish)
            previous = next
        }
    }

    // MARK: Layout

    func testLayoutSlotsDontOverlap() {
        let land = HarborLayout.landSlots
        let rim = HarborLayout.landmarkSlots
        for (i, a) in land.enumerated() {
            for b in land[(i + 1)...] { XCTAssertGreaterThanOrEqual(simd_distance(a, b), 0.59, "\(a) vs \(b)") }
            for b in rim { XCTAssertGreaterThanOrEqual(simd_distance(a, b), 0.59, "\(a) vs landmark \(b)") }
        }
        for (i, a) in rim.enumerated() {
            for b in rim[(i + 1)...] { XCTAssertGreaterThanOrEqual(simd_distance(a, b), 0.9, "\(a) vs \(b)") }
        }
    }

    func testEverythingOnTheIslandSitsOnTheGround() {
        for slot in HarborLayout.landSlots + HarborLayout.landmarkSlots {
            XCTAssertGreaterThan(HarborLayout.groundHeight(x: slot.x, z: slot.y), 0.05, "Slot \(slot) would float or sink.")
        }
        for spot in [HarborLayout.craftsSpot, HarborLayout.lookoutSpot, HarborLayout.signalTowerSpot, HarborLayout.campfireSpot, HarborLayout.leanToSpot, HarborLayout.hullSpot, HarborLayout.raftSpot, HarborLayout.fishingSpot] {
            XCTAssertGreaterThan(HarborLayout.groundHeight(x: spot.x, z: spot.y), 0, "\(spot) is in the sea.")
        }
        XCTAssertEqual(HarborLayout.groundHeight(x: 10, z: 10), 0, "Off the island is sea level.")
    }

    func testLayoutPlacesEveryBuildLandmarkAndTheCurrentScaffold() {
        let weeks = Array(repeating: HarborWeek(points: 150, met: true), count: 4)
        let state = harbor(weeks, current: 30)
        let layout = HarborLayout.make(state)
        let ids = layout.placements.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "Ids are unique, so the scene can diff by id.")
        XCTAssertEqual(layout.placements.filter { if case .landmark = $0.item { return true }; return false }.count, 4)
        XCTAssertEqual(layout.placements.filter { if case .scaffold = $0.item { return true }; return false }.count, 1)
        XCTAssertEqual(layout.boats.count, state.boats)
        // Upgrades change a home that's already placed; everything else on land has a place of its own.
        let landBuilds = state.completedProjects.filter { !$0.isBoat && $0.upgrades == nil }.count
        XCTAssertEqual(layout.placements.filter { $0.id.hasPrefix("project-") }.count, landBuilds)
        XCTAssertEqual(layout.villagers, min(state.villagers, HarborLayout.maxVillagersShown))
    }

    func testThePierScaffoldGrowsWithEveryPlank() {
        let early = HarborLayout.make(harbor([], current: 3))
        guard case .scaffold(.pier, let fraction)? = early.placements.first(where: { $0.id.hasPrefix("scaffold") })?.item else {
            return XCTFail("The first build is the pier.")
        }
        XCTAssertEqual(fraction, 3.0 / 12.0, accuracy: 0.0001)
    }

    // MARK: The village comes back

    private func ruins(_ layout: HarborLayout) -> [HarborLayout.Placement] {
        layout.placements.filter {
            switch $0.item {
            case .ruin, .ruinedLandmark: true
            default: false
            }
        }
    }

    func testTheIslandStartsInRuinsAndEveryRepairStandsWhereItsRuinLay() {
        for founder in [nil] + HarborFounder.allCases.map(Optional.some) {
            func state(_ points: Double) -> HarborState {
                HarborState.compute(closedWeeks: [], currentWeekPoints: points, currentWeekMet: false, founder: founder, playerID: "p")
            }
            let start = HarborLayout.make(state(0))
            XCTAssertEqual(ruins(start).count, HarborState.repairCount - 1 + HarborLayout.landmarkSlots.count, "All but the pier, which is already being worked on.")
            XCTAssertEqual(start.repairs, 0)
            XCTAssertTrue(start.mended.isEmpty)
            XCTAssertEqual(start.landStage, 0)

            let spots = Dictionary(uniqueKeysWithValues: ruins(start).map { ($0.id, $0.position) })
            let done = HarborLayout.make(state(376))
            XCTAssertEqual(done.repairs, HarborState.repairCount)
            XCTAssertFalse(done.placements.contains { if case .ruin = $0.item { return true }; return false }, "Nothing's left broken.")
            for index in 1..<HarborState.repairCount {
                guard let built = done.placements.first(where: { $0.id == "project-\(index)" }) else { continue }
                XCTAssertEqual(SIMD2(built.position.x, built.position.z), spots["ruin-\(index)"].map { SIMD2($0.x, $0.z) })
            }
        }
    }

    func testRuinsOnlyEverGoAway() {
        var last = Int.max, stage = 0, repairs = 0
        for points in stride(from: 0.0, through: 3000, by: 12) {
            let layout = HarborLayout.make(harbor([], current: points))
            XCTAssertLessThanOrEqual(ruins(layout).count, last)
            XCTAssertGreaterThanOrEqual(layout.landStage, stage)
            XCTAssertGreaterThanOrEqual(layout.repairs, repairs)
            last = ruins(layout).count; stage = layout.landStage; repairs = layout.repairs
        }
        XCTAssertGreaterThan(stage, 2, "New land keeps coming after the repairs.")
    }

    func testAShipwreckWashesUpBesideTheWholeRuinedVillage() {
        let state = HarborState.compute(closedWeeks: [], currentWeekPoints: 5, currentWeekMet: false, founder: .fisher, playerID: "p", shipwreck: true, currentWeekTarget: 80)
        XCTAssertEqual(ruins(HarborLayout.make(state)).count, HarborState.repairCount + HarborLayout.landmarkSlots.count)
    }

    func testUpgradesImproveHomesInPlaceAndNeverPassTheTopLevel() {
        for founder in [nil] + HarborFounder.allCases.map(Optional.some) {
            var levels: [Int: Int] = [:]
            var homes = Set<Int>()
            for index in 0..<400 {
                let project = HarborState.project(at: index, founder: founder)
                if project.isHome { homes.insert(index) }
                guard let target = project.upgrades else { continue }
                XCTAssertTrue(homes.contains(target), "Build \(index) upgrades a home that already stands.")
                XCTAssertEqual(project.level, levels[target, default: 1] + 1, "One level at a time.")
                XCTAssertLessThanOrEqual(project.level, HarborState.maxHomeLevel)
                levels[target] = project.level
            }
            XCTAssertGreaterThan(levels.count, 20)
        }
    }

    func testTheFinishedLineSaysWhoItHelped() {
        // Pier 12, net rack 16, first hut 20.
        XCTAssertNil(harbor([]).finishedLine)
        XCTAssertEqual(harbor([], current: 12).finishedLine, "Fishing pier repaired.")
        XCTAssertEqual(harbor([], current: 48).finishedLine, "First hut repaired. 2 people moved in.")
        XCTAssertEqual(harbor([], current: 132).finishedLine, "Second hut repaired. 2 people moved in. New land: north field.")
        XCTAssertEqual(harbor([], current: 376).finishedLine, "Sailboat repaired. The whole village is mended. Next: the orchard. New land: east meadow.")
    }

    func testNewLandTouchesTheIslandAndLeavesTheBoatsRoom() {
        XCTAssertGreaterThan(HarborLand.districts.count, 20)
        for (index, district) in HarborLand.districts.enumerated() {
            let joined = (0..<72).contains { k in
                let a = Float(k) / 72 * 2 * .pi
                let p = district.mass.center + SIMD2(cos(a), sin(a)) * district.mass.sand.shore(a) * 0.97
                return HarborLayout.groundHeight(x: p.x, z: p.y, stage: index) > 0
            }
            XCTAssertTrue(joined, "\(district.name) is an island of its own.")
        }
        for index in 0..<8 {
            let p = HarborLayout.mooring(index)
            XCTAssertEqual(HarborLayout.groundHeight(x: p.x, z: p.z, stage: 36), 0, "Mooring \(index) is on dry land.")
        }
    }

    func testAFriendsHarborIsDrawnFromCounts() {
        let friend = HarborState.display(builds: 5, landmarks: 2)
        XCTAssertEqual(friend.completedProjects.count, 5)
        XCTAssertEqual(friend.landmarks.count, 2)
        XCTAssertEqual(friend.boats, 1)
        XCTAssertEqual(friend.sharks, 0)
    }

    // MARK: Live card

    func testLiveSummaryBandsAndNextPointCountdown() {
        let zones = HeartRateZones.compute(age: 30, gender: .woman)
        XCTAssertEqual(LiveSessionSummary.band(for: zones.zone2.lowerBound - 10, zones: zones), .warm)
        XCTAssertEqual(LiveSessionSummary.band(for: zones.zone3.lowerBound + 1, zones: zones), .tempo)
        XCTAssertEqual(LiveSessionSummary.band(for: zones.zone4.upperBound + 5, zones: zones), .max)
        XCTAssertEqual(LiveSessionSummary.secondsToNextPoint(fractionDone: 0.5, pointsPerMinute: 2), 15)
        XCTAssertNil(LiveSessionSummary.secondsToNextPoint(fractionDone: 0.5, pointsPerMinute: 0))

        let start = Date(timeIntervalSince1970: 1_000_000)
        let readings = (0..<120).map { i in
            let at = start.addingTimeInterval(TimeInterval(i * 5))
            return HeartRateReading(bpm: Effort.tempo, start: at, end: at)
        }
        let summary = LiveSessionSummary.make(bpm: Int(Effort.tempo), sessionStart: start, readings: readings, zones: zones, now: start.addingTimeInterval(600))
        XCTAssertEqual(summary.sessionMinutes, 10)
        XCTAssertEqual(summary.band, .tempo)
        XCTAssertEqual(summary.pointsPerMinute, 2, accuracy: 0.01)
        XCTAssertEqual(summary.sessionPoints, 20, accuracy: 0.5)
    }
}
