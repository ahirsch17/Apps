import Foundation
import Combine

enum RacePhase: Equatable {
    case idle
    case buffering(stationIndex: Int, secondsRemaining: Int)
    case pacing(stationIndex: Int)
    case redAlert(stationIndex: Int)
    case finished
}

/// Always the same shape: big title line + smaller subtitle line.
struct HandoffSlot: Equatable {
    let title: String
    let subtitle: String
}

enum EstimateStatus: Equatable {
    case ahead
    case onPace
    case behind
}

@MainActor
final class RaceEngine: ObservableObject {
    @Published private(set) var phase: RacePhase = .idle
    @Published private(set) var centerText: String = "Ready"
    @Published private(set) var stationTitle: String = "Run 1K"
    @Published private(set) var estimateText: String = ""
    @Published private(set) var estimateStatus: EstimateStatus = .onPace
    @Published private(set) var activeSlot: HandoffSlot?
    @Published private(set) var upcomingSlot: HandoffSlot?
    @Published private(set) var isFlashingRed = false
    /// 0...1 through the current station, or through the break before it.
    @Published private(set) var fraction: Double = 0
    /// Who's working right now. Nil on runs, when it's both.
    @Published private(set) var athlete: Int?
    /// The plan being raced. Nil until the iPhone sends one.
    @Published private(set) var plan: RacePlan?

    private var legs: [Leg] = []
    private let link = PhoneLink()
    private let keepAlive = WorkoutKeepAlive()
    private var estimatedFinishSeconds: TimeInterval = 0
    private var phaseStartDate: Date?
    private var bufferDuration: TimeInterval = 0
    private var timer: AnyCancellable?
    private var inputLockedUntil: Date = .distantPast
    private var raceStartedAt: Date?

    init() {
        getReady(with: RacePlan.saved())
        link.onPlan = { [weak self] in self?.receive($0) }
        link.start()
        startTicker()
        #if DEBUG
        jumpForScreenshots()
        #endif
    }

    /// Their name, when there's someone to tell apart.
    var athleteName: String? {
        guard let plan, plan.division.isPair, let athlete else { return nil }
        return plan.athletes[athlete].name
    }

    /// A plan that arrives mid-race is kept for the next one.
    private func receive(_ new: RacePlan) {
        new.save()
        if phase == .idle { getReady(with: new) }
    }

    private func getReady(with new: RacePlan?) {
        plan = new
        legs = new?.legs ?? []
        phase = .idle
        isFlashingRed = false
        fraction = 0
        athlete = nil
        activeSlot = nil
        upcomingSlot = nil
        phaseStartDate = nil
        raceStartedAt = nil
        centerText = "Ready"
        stationTitle = legs.first?.shortName ?? ""
        estimatedFinishSeconds = Double(new?.finish ?? 0)
        estimateText = Self.formatEstimate(estimatedFinishSeconds)
        estimateStatus = .onPace
    }

    #if DEBUG
    /// HYROX_STATION=1 HYROX_AT=0.4 opens partway through a station; HYROX_AT=break opens in the break before it.
    /// HYROX_EXAMPLE=1 uses the example plan instead of one from the phone.
    private func jumpForScreenshots() {
        let env = ProcessInfo.processInfo.environment
        if env["HYROX_EXAMPLE"] != nil { getReady(with: .example) }
        guard plan != nil else { return }
        guard let index = env["HYROX_STATION"].flatMap(Int.init) else { return }
        guard index < legs.count else { return finishRace() }
        if env["HYROX_AT"] == "break" { return beginBuffer(for: index, duration: 60) }
        beginPacing(stationIndex: index)
        let at = env["HYROX_AT"].flatMap(Double.init) ?? 0
        phaseStartDate = Date().addingTimeInterval(-at * Double(legs[index].seconds))
    }
    #endif

    func handleTap() {
        guard Date() >= inputLockedUntil else { return }

        switch phase {
        case .idle:
            guard plan != nil else { return }
            keepAlive.start()
            raceStartedAt = Date()
            beginPacing(stationIndex: 0)
            lockInput(for: 1.0)

        case .buffering:
            break

        case .pacing(let index), .redAlert(let index):
            advanceFromStation(index)
            lockInput(for: 1.2)

        case .finished:
            getReady(with: RacePlan.saved() ?? plan)
            lockInput(for: 1.0)
        }
    }

    private func lockInput(for seconds: TimeInterval) {
        inputLockedUntil = Date().addingTimeInterval(seconds)
    }

    // MARK: - Transitions

    private func advanceFromStation(_ index: Int) {
        applyPaceDelta(for: index)

        let nextIndex = index + 1
        guard nextIndex < legs.count else {
            finishRace()
            return
        }
        guard let plan else { return }
        beginBuffer(for: nextIndex, duration: legs[index].isRun ? plan.afterRun : plan.afterStation)
    }

    private func applyPaceDelta(for index: Int) {
        guard let start = phaseStartDate else { return }
        let actual = Date().timeIntervalSince(start)
        let planned = Double(legs[index].seconds)
        estimatedFinishSeconds += actual - planned
        estimateText = Self.formatEstimate(estimatedFinishSeconds)
        refreshEstimateStatus()
    }

    private func refreshEstimateStatus() {
        let delta = estimatedFinishSeconds - Double(plan?.finish ?? 0)
        if delta < -2 {
            estimateStatus = .ahead
        } else if delta > 2 {
            estimateStatus = .behind
        } else {
            estimateStatus = .onPace
        }
    }

    private func beginBuffer(for stationIndex: Int, duration: TimeInterval) {
        isFlashingRed = false
        bufferDuration = duration
        phaseStartDate = Date()
        let secs = max(1, Int(ceil(duration)))
        phase = .buffering(stationIndex: stationIndex, secondsRemaining: secs)
        let station = legs[stationIndex]
        stationTitle = station.shortName
        centerText = "\(secs)s"
        refreshAssignment(stationIndex: stationIndex, progress: 0)
    }

    private func beginPacing(stationIndex: Int) {
        isFlashingRed = false
        phaseStartDate = Date()
        phase = .pacing(stationIndex: stationIndex)
        fraction = 0
        let station = legs[stationIndex]
        stationTitle = station.shortName
        centerText = ProgressFormatting.format(0, unit: station.unit)
        refreshAssignment(stationIndex: stationIndex, progress: 0)
    }

    private func enterRedAlert(stationIndex: Int) {
        phase = .redAlert(stationIndex: stationIndex)
        isFlashingRed = true
        let station = legs[stationIndex]
        stationTitle = station.shortName
        centerText = ProgressFormatting.format(station.total, unit: station.unit)
        refreshAssignment(stationIndex: stationIndex, progress: station.total)
    }

    private func finishRace() {
        phase = .finished
        isFlashingRed = false
        stationTitle = "Finish"
        fraction = 1
        athlete = nil
        let elapsed = raceStartedAt.map { Date().timeIntervalSince($0) } ?? estimatedFinishSeconds
        centerText = Self.formatEstimate(elapsed)
        estimateText = centerText
        activeSlot = nil
        upcomingSlot = nil
        phaseStartDate = nil
        keepAlive.stop()
    }

    // MARK: - Ticker

    private func startTicker() {
        timer = Timer.publish(every: 0.05, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] now in
                self?.tick(now: now)
            }
    }

    private func tick(now: Date) {
        switch phase {
        case .idle, .finished:
            isFlashingRed = false

        case .buffering(let stationIndex, _):
            guard let start = phaseStartDate else { return }
            let remaining = bufferDuration - now.timeIntervalSince(start)
            if remaining <= 0 {
                beginPacing(stationIndex: stationIndex)
            } else {
                let secs = max(1, Int(ceil(remaining)))
                phase = .buffering(stationIndex: stationIndex, secondsRemaining: secs)
                centerText = "\(secs)s"
                fraction = max(0, remaining / bufferDuration)
                refreshAssignment(stationIndex: stationIndex, progress: 0)
            }

        case .pacing(let stationIndex):
            guard let start = phaseStartDate else { return }
            let station = legs[stationIndex]
            let elapsed = now.timeIntervalSince(start)
            if elapsed >= Double(station.seconds) {
                enterRedAlert(stationIndex: stationIndex)
                return
            }
            let rate = station.total / Double(station.seconds)
            let progress = min(station.total, elapsed * rate)
            centerText = ProgressFormatting.format(progress, unit: station.unit)
            fraction = elapsed / Double(station.seconds)
            refreshAssignment(stationIndex: stationIndex, progress: progress)

        case .redAlert:
            isFlashingRed = Int(now.timeIntervalSince1970 * 4) % 2 == 0
        }
    }

    private static func formatEstimate(_ seconds: TimeInterval) -> String {
        ProgressFormatting.clock(Int(seconds.rounded()))
    }

    // MARK: - Handoff

    private func refreshAssignment(stationIndex: Int, progress: Double) {
        let slots = handoffSlots(stationIndex: stationIndex, progress: progress)
        activeSlot = slots.active
        upcomingSlot = slots.upcoming
        athlete = slots.who
    }

    private func handoffSlots(stationIndex: Int, progress: Double) -> (who: Int?, active: HandoffSlot?, upcoming: HandoffSlot?) {
        let leg = legs[stationIndex]
        let nextStation = legs.indices.contains(stationIndex + 1)
            ? HandoffSlot(title: legs[stationIndex + 1].shortName, subtitle: "") : nil
        guard !leg.turns.isEmpty else { return (nil, nil, nextStation) }

        // This turn, then the next one, or the next station on the last turn.
        let now = leg.turnIndex(at: progress)
        let next = leg.turns.indices.contains(now + 1) ? slot(leg.turns[now + 1], leg) : nextStation
        return (leg.turns[now].who, slot(leg.turns[now], leg), next)
    }

    private func slot(_ turn: Turn, _ leg: Leg) -> HandoffSlot {
        let name = plan.flatMap { $0.division.isPair ? $0.athletes[turn.who].name : nil }
        return HandoffSlot(title: name ?? "", subtitle: ProgressFormatting.amount(turn.amount, unit: leg.unit))
    }
}
