import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var showProfile = false
    @State private var showHarbor = false
    /// The island opens on what to build next.
    @State private var choosesBuild = false
    @State private var showSetupCheck = false
    @State private var showHealthHelp = false
    @State private var showBandPicker = false
    @State private var revealing: HarborLandmark?
    @State private var startingWatch = false
    @State private var watchStartTimeout: Task<Void, Never>?
    @State private var liveMessage: String?
    @State private var toast: String?
    /// Good news arriving together is shown one after another, never on top of itself.
    @State private var toastQueue: [String] = []
    @State private var lastKeepsakes = -1
    @State private var lastPlanks = -1
    @State private var lastProjects = -1
    @State private var lastChests: Set<String>?
    @State private var showFounderPick = false
    @State private var founderPickForExistingPlayer = false
    @State private var scrollTarget: String?
    @State private var openingChests: [HarborChest] = []
    @State private var showCollection = false
    @State private var showsStores = false
    /// Keeps pulling Health while Home is open, for samples that arrive through Health rather than a live stream.
    @State private var healthPollTask: Task<Void, Never>?

    private let hub = LiveHeartRateHub.shared
    private let watch = WatchLiveLink.shared
    private let band = BluetoothHeartRateMonitor.shared

    /// The session, not the last reading: pressing End has to change the screen at once.
    private var isLive: Bool { hub.sessionActive }

    // Split in three so the compiler can check it quickly on every build target.
    var body: some View {
        updatingScreen
        .onDisappear { healthPollTask?.cancel(); healthPollTask = nil }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await programStore.refresh(modelContext: modelContext) }
                startHealthPoll()
            } else {
                healthPollTask?.cancel()
                healthPollTask = nil
            }
            keepScreenAwakeWhileLive()
        }
        .onChange(of: hub.sessionStartedAt, initial: true) { old, started in
            keepScreenAwakeWhileLive()
            guard started != nil else {
                if old != nil { LogHaptics.success() }
                return
            }
            // The Watch answered, or a band started streaming.
            watchStartTimeout?.cancel()
            if startingWatch { LogHaptics.thunk() }
            startingWatch = false
            liveMessage = nil
        }
        .onChange(of: showProfile) { _, showing in
            guard !showing else { return }
            Task { await programStore.refresh(modelContext: modelContext) }
        }
    }

    @ViewBuilder
    private var screen: some View {
        let harbor = programStore.harbor
        ZStack(alignment: .top) {
            PaperBackground()

            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    masthead
                        .padding(.horizontal, 20)

                    if let problem = programStore.healthProblem, !hub.isLive {
                        HealthWarningBanner(problem: problem, device: programStore.healthDevice) { showHealthHelp = true }
                            .padding(.horizontal, 20)
                    }

                    if let target = programStore.comebackNoticeTarget, programStore.weekPoints > 0 {
                        welcomeBackCard(target: target)
                            .padding(.horizontal, 20)
                    }

                    hero(harbor)

                    VStack(alignment: .leading, spacing: 18) {
                        // First under the card: the one button you need mid-workout shouldn't take scrolling.
                        if isLive {
                            Button(action: endSession) {
                                Text("End session")
                                    .foregroundStyle(Logbook.signal)
                                    .frame(maxWidth: .infinity, minHeight: 52)
                            }
                            .buttonStyle(LogbookButtonStyle(kind: .outline))
                        } else {
                            if let finished = hub.finished, finished.end.timeIntervalSinceNow > -12 * 3600 {
                                SessionRecapCard(
                                    minutes: finished.minutes,
                                    points: Int(sessionPoints(finished).rounded(.down)),
                                    remaining: max(programStore.periodTarget - Int(programStore.weekPoints.rounded(.down)), 0),
                                    nextLandmark: harbor.nextLandmark.name.lowercased(),
                                    haul: programStore.haul(fromSession: sessionPoints(finished), activity: sessionActivity(finished)),
                                    onSeeIsland: { revealing = nil; showHarbor = true },
                                    onDone: { withAnimation { hub.dismissFinished() } }
                                )
                            }
                            GoLiveCard(
                                starting: startingWatch,
                                bandName: band.savedDeviceName,
                                hasWatch: watch.isPaired,
                                message: liveMessage,
                                onWatch: startWatch,
                                onBand: { showBandPicker = true }
                            )
                        }

                        BuildingNowRow(harbor: harbor, weekPoints: Int(programStore.weekPoints.rounded(.down)), weekGoal: programStore.periodTarget, isPicked: programStore.hasPickedBuild)
                            .cardPanel()
                            .opens { revealing = nil; choosesBuild = harbor.canChooseBuild; showHarbor = true }

                        if !isLive {
                            StoryCard(harbor: harbor)
                                .opens { revealing = nil; showHarbor = true }
                                .accessibilityHint("Opens your island")
                                .id("story")
                        }

                        // Today's small goal sits near the top, so there's always something within reach.
                        VisitorRow(harbor: harbor, todayPoints: programStore.todayPoints)
                            .cardPanel()
                            .opens { showCollection = true }
                            .id("visitor")
                            .onChange(of: harbor.animals.count) { old, new in animalsArrived(from: old, to: new) }

                        // What the island needs from this week, before what's merely nice.
                        if !harbor.isCampStage {
                            IslandLifeRow(harbor: harbor, isOpen: showsStores)
                                .cardPanel()
                                .opens { withAnimation(.easeOut(duration: 0.25)) { showsStores.toggle() } }
                                .accessibilityHint(showsStores ? "Hides the details" : "Shows who does what")
                            FortressRow(fortress: harbor.fortress)
                                .cardPanel()
                                .opens { revealing = nil; showHarbor = true }
                        }

                        if !harbor.isCampStage, harbor.camp != nil || harbor.sharks > 0 || harbor.defenses.tier > 0 {
                            DefensesRow(defenses: harbor.defenses, sharks: harbor.sharks, founder: harbor.founder)
                                .cardPanel()
                                .opens { revealing = nil; showHarbor = true }
                        }

                        let pendingChests = programStore.pendingChests
                        if !pendingChests.isEmpty || harbor.collection.uniqueCount > 0 {
                            ChestsCard(
                                pending: pendingChests.count,
                                collection: harbor.collection,
                                onOpen: { openingChests = pendingChests },
                                onCollection: { showCollection = true }
                            )
                        }

                        if harbor.isCampStage, let camp = harbor.camp {
                            CampLogCard(camp: camp, weekPoints: Int(programStore.weekPoints.rounded(.down)), weekGoal: programStore.periodTarget)
                                .id("quests")
                        } else {
                            SideQuestsCard(quests: harbor.quests)
                                .id("quests")
                        }

                        LedgerSection("This week") {
                            EmberWeekView(
                                dates: programStore.currentPeriod.datesInPeriod(),
                                pointsByDay: programStore.dayPointsInPeriod,
                                periodTarget: programStore.periodTarget
                            )
                            .padding(.top, 4)
                        }

                        if let error = programStore.refreshError {
                            Text(error)
                                .font(Logbook.note(14))
                                .foregroundStyle(Logbook.inkSoft)
                                .frame(maxWidth: .infinity)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.top, 8)
                .padding(.bottom, 40)
                .animation(.easeInOut(duration: 0.3), value: isLive)
            }
            .refreshable { await programStore.refresh(modelContext: modelContext) }
            .onChange(of: scrollTarget) { _, target in
                guard let target else { return }
                withAnimation { proxy.scrollTo(target, anchor: .bottom) }
            }
            }

            Color.clear
                .frame(height: 0)
                .background(alignment: .bottom) {
                    Logbook.paper.opacity(0.96)
                        .frame(height: 80)
                        .ignoresSafeArea(edges: .top)
                }
                .allowsHitTesting(false)

            if let toast {
                HStack(spacing: 10) {
                    InkIconView(.check, size: 16, color: Logbook.seafoam, weight: 2.2)
                    Text(toast)
                        .font(Logbook.text(15, .semibold))
                        .foregroundStyle(Logbook.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 14)
                .floatingPanel()
                .padding(.top, 6)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .preferredColorScheme(.light)
        .sheet(isPresented: $showProfile) {
            ProfileView()
                .presentationBackground(StokeTheme.cream)
        }
        .sheet(isPresented: $showSetupCheck) { SetupCheckView() }
        .sheet(isPresented: $showHealthHelp) {
            if let problem = programStore.healthProblem {
                HealthHelpSheet(
                    problem: problem,
                    device: programStore.healthDevice,
                    onStartWatch: watch.isPaired ? startWatch : nil,
                    onFullCheck: {
                        // Wait for this sheet to finish closing before opening the next.
                        Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(450))
                            showSetupCheck = true
                        }
                    }
                )
                .presentationDetents(problem == .nothingAtAll ? [.large] : [.medium, .large])
            }
        }
        .sheet(isPresented: $showBandPicker) {
            BandPickerSheet(monitor: band)
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $showHarbor) {
            HarborView(reveal: revealing, stepsAside: isLive, choosesBuild: choosesBuild)
                .onDisappear { choosesBuild = false }
        }
        .fullScreenCover(isPresented: $showFounderPick) {
            FounderPickView(isExistingPlayer: founderPickForExistingPlayer) { pick in
                programStore.chooseFounder(pick, freshStart: !founderPickForExistingPlayer)
                showFounderPick = false
            }
        }
        .fullScreenCover(isPresented: Binding(get: { !openingChests.isEmpty }, set: { if !$0 { openingChests = [] } })) {
            ChestOpenView(
                chests: openingChests,
                allChests: programStore.harbor.chests,
                startOpen: Self.demoChestStartsOpen,
                onOpened: { programStore.markChestsOpened($0) },
                onDone: { openingChests = [] }
            )
        }
        .sheet(isPresented: $showCollection) {
            CollectionView(collection: programStore.harbor.collection, animals: programStore.harbor.animals)
        }
    }

    private var updatingScreen: some View {
        screen
        .task {
            if programStore.founder == nil {
                founderPickForExistingPlayer = programStore.harbor.lifetimePoints > 0 || !programStore.closedWeeks.isEmpty
                showFounderPick = true
            }
            await programStore.refresh(modelContext: modelContext)
            lastPlanks = programStore.harbor.planksLaid
            lastProjects = programStore.harbor.completedProjects.count
            lastChests = Set(programStore.harbor.chests.map(\.id))
            lastKeepsakes = HarborKeepsakes.earned(points: programStore.harbor.defenses.points)
            #if DEBUG
            openDemoScreen()
            #endif
            presentRevealIfDue()
            startHealthPoll()
        }
        .onChange(of: programStore.harbor.planksLaid) { _, planks in
            reactToPlanks(planks)
        }
        .onChange(of: programStore.harbor.camp?.built.count ?? 0) { old, new in
            guard lastPlanks >= 0, new > old, let camp = programStore.harbor.camp, let step = camp.built.last, step != .raft else { return }
            show(toast: camp.isFinished ? "Camp's done. Now mend the village." : step.doneLine)
            LogHaptics.success()
        }
        .onChange(of: Int(programStore.harbor.camp?.points ?? 0)) { old, new in
            if isLive, programStore.harbor.isCampStage, new > old { LogHaptics.tick() }
        }
        .onChange(of: HarborKeepsakes.earned(points: programStore.harbor.defenses.points)) { _, count in
            defer { lastKeepsakes = count }
            guard lastKeepsakes >= 0, count > lastKeepsakes,
                  let name = HarborKeepsakes.name(count - 1, stage: HarborLayout.landStage(of: programStore.harbor)) else { return }
            show(toast: name)
            LogHaptics.success()
        }
        .onChange(of: GoalMarks.checkpointsPassed(points: programStore.weekPoints, target: programStore.periodTarget)) { old, new in
            // Meeting the goal has its own reveal.
            guard lastPlanks >= 0, new > old, !programStore.goalMetThisWeek else { return }
            show(toast: GoalMarks.checkpoints[new - 1].name)
            LogHaptics.success()
        }
        .onChange(of: programStore.harbor.chests.count) { _, _ in
            let chests = programStore.harbor.chests
            defer { lastChests = Set(chests.map(\.id)) }
            guard let lastChests, let newest = chests.last(where: { !lastChests.contains($0.id) }) else { return }
            show(toast: "Chest aboard: \(newest.title)")
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        .onChange(of: programStore.harbor.landmarks.count) { _, _ in
            presentRevealIfDue()
        }
        .onChange(of: programStore.fortressRevealPending || programStore.villageMovePending) { _, _ in
            presentRevealIfDue()
        }
        .onChange(of: showHarbor) { _, showing in
            if !showing { presentRevealIfDue() }
        }
        .onChange(of: showFounderPick) { _, showing in
            if !showing { presentRevealIfDue() }
        }
    }

    // MARK: - Masthead

    private var masthead: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Week \(programStore.weekNumber)")
                    .font(Logbook.display(34))
                    .foregroundStyle(Logbook.ink)
                    .lineLimit(1)
                    .fixedSize()
                    .accessibilityAddTraits(.isHeader)
                if !isLive {
                    LogLabel(Date.now.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                }
            }
            Spacer(minLength: 0)
            if isLive {
                HStack(spacing: 5) {
                    Circle().fill(Logbook.seafoam).frame(width: 9, height: 9)
                    Text("Live")
                        .font(Logbook.text(16, .semibold))
                        .foregroundStyle(Logbook.seafoam)
                }
            } else if programStore.consecutiveWeeksMet >= 2 {
                Text("\(programStore.consecutiveWeeksMet) weeks in a row")
                    .font(Logbook.text(14, .semibold))
                    .foregroundStyle(Logbook.seafoam)
            }
            Button { showProfile = true } label: {
                Text(initial)
                    .font(Logbook.heading(18))
                    .foregroundStyle(Logbook.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 4)
                    .frame(width: 46, height: 46)
                    .background {
                        ZStack {
                            Circle().fill(Logbook.ink).offset(y: 3)
                            Circle().fill(Logbook.rope)
                            Circle().strokeBorder(Logbook.ink, lineWidth: Logbook.outline)
                        }
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Profile")
        }
        .frame(minHeight: 44)
    }

    private var initial: String {
        programStore.displayName.first.map { String($0).uppercased() } ?? "You"
    }

    // MARK: - Hero

    /// Health hasn't answered yet and nothing is saved: don't flash "0 pts, behind pace".
    private var checkingLog: Bool {
        programStore.lastRefreshed == nil && programStore.dayPointsInPeriod.isEmpty && programStore.weekPoints == 0
    }

    /// The island, full bleed, with this week's tally (or the live log entry) laid over it.
    private func hero(_ harbor: HarborState) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                // Kept through brief interruptions (a banner, Control Center): rebuilding the island takes a moment.
                if scenePhase != .background && !showHarbor {
                    HarborSceneView(state: programStore.islandOnShow, style: .card)
                        .allowsHitTesting(false)
                } else {
                    Logbook.seaPale
                }
                if harbor.sharks > 0 {
                    HStack(spacing: 6) {
                        InkIconView(.shark, size: 16, color: Logbook.paper, weight: 2)
                        Text("\(harbor.sharks) \(harbor.sharks == 1 ? "shark" : "sharks") circling")
                            .font(Logbook.text(13, .semibold))
                            .foregroundStyle(Logbook.paper)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .islandChip(RoundedRectangle(cornerRadius: 14, style: .continuous), fill: Logbook.signal)
                    .padding(20)
                }
            }
            .frame(height: isLive ? 250 : 320)
            .clipped()
            .overlay(alignment: .top) { Rectangle().fill(Logbook.ink).frame(height: Logbook.outline) }
            .overlay(alignment: .bottom) { Rectangle().fill(Logbook.ink).frame(height: Logbook.outline) }
            .contentShape(Rectangle())
            .onTapGesture { revealing = nil; showHarbor = true }
            .accessibilityElement()
            .accessibilityLabel(HarborSceneView.accessibilitySummary(harbor))
            .accessibilityHint("Opens your harbor")
            .accessibilityAddTraits(.isButton)

            Group {
                if isLive {
                    liveCard(harbor)
                } else {
                    tallySlip(harbor)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 18)
            .floatingPanel()
            .padding(.horizontal, 14)
            .padding(.top, isLive ? -64 : -72)
            .padding(.bottom, 4)
        }
    }

    private func tallySlip(_ harbor: HarborState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                if checkingLog {
                    Text("––")
                        .font(Logbook.display(54))
                        .foregroundStyle(Logbook.inkFaint)
                } else {
                    Text("\(Int(programStore.weekPoints.rounded(.down)))")
                        .font(Logbook.display(54))
                        .foregroundStyle(Logbook.ink)
                        .contentTransition(.numericText(value: programStore.weekPoints))
                }
                Text(programStore.nextMark.map { "of \($0) points" } ?? "points")
                    .font(Logbook.text(17, .medium))
                    .foregroundStyle(Logbook.inkSoft)
                Spacer(minLength: 0)
                if programStore.goalMetThisWeek && !checkingLog {
                    Stamp(top: "Goal", main: "Met", color: Logbook.seafoam, size: 64, tilt: -10)
                        .padding(.bottom, -10)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            InkGauge(
                fraction: checkingLog ? 0 : GoalMarks.fraction(points: programStore.weekPoints, target: programStore.periodTarget),
                pace: checkingLog || programStore.goalMetThisWeek ? nil : programStore.paceRingDisplayFraction(),
                tint: Logbook.seafoam,
                ticks: checkingLog || programStore.goalMetThisWeek ? [] : GoalMarks.checkpoints.map(\.share)
            )
            Text(checkingLog ? "Reading your heart rate…" : paceLine(harbor))
                .font(Logbook.note(16))
                .foregroundStyle(checkingLog ? Logbook.inkSoft : Logbook.ink)
            Label {
                Text("Points from Apple Health")
            } icon: {
                Image(systemName: "heart.fill").accessibilityHidden(true)
            }
                .font(Logbook.text(12, .medium))
                .foregroundStyle(Logbook.inkSoft)
                .labelStyle(.titleAndIcon)
            if let caption = programStore.goalCaption, !checkingLog {
                Text(caption)
                    .font(Logbook.text(14))
                    .foregroundStyle(Logbook.inkSoft)
            }
            if !checkingLog { StreakLine(streak: programStore.dayStreak) }
        }
        .accessibilityElement(children: .combine)
    }

    private func paceLine(_ harbor: HarborState) -> String {
        if programStore.goalMetThisWeek {
            guard let mark = programStore.nextMark else { return "Goal met, and every bonus chest is in." }
            return GoalMarks.reached(points: programStore.weekPoints, target: programStore.periodTarget) == 0
                ? "Goal met. Stretch goal: \(mark), for a bonus chest."
                : "Past your stretch goal. Next bonus chest at \(mark)."
        }
        if programStore.healthProblem == .nothingAtAll, programStore.weekPoints <= 0 {
            return "Waiting for heart rate. Connect a Watch or band to start earning points."
        }
        let remaining = max(programStore.periodTarget - Int(programStore.weekPoints.rounded(.down)), 0)
        let expected = programStore.expectedPointsSoFar()
        let next = harbor.nextLandmark.name.lowercased()
        if programStore.weekPoints + 0.5 >= expected {
            return "On pace. \(remaining) to the \(next)."
        }
        if harbor.camp?.isActive == true {
            return "No rush this week. \(remaining) to the \(next)."
        }
        // Nobody is behind on the first day of a week.
        if Calendar.current.isDateInToday(programStore.currentPeriod.start) {
            return "New week. \(remaining) to the \(next)."
        }
        let gap = Int((expected - programStore.weekPoints).rounded(.up))
        return "\(gap) \(gap == 1 ? "point" : "points") to catch up. \(remaining) to the \(next)."
    }

    private func liveCard(_ harbor: HarborState) -> some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let summary = LiveSessionSummary.make(
                bpm: hub.currentBpm,
                sessionStart: hub.sessionStartedAt,
                readings: hub.sessionStartedAt.map { hub.readings(from: $0, to: context.date) } ?? [],
                zones: programStore.zones,
                now: context.date
            )
            LiveSessionCard(
                summary: summary,
                sourceLabel: hub.activeSource?.label ?? "Apple Watch",
                weekPoints: Int(programStore.weekPoints.rounded(.down)),
                periodTarget: programStore.nextMark ?? programStore.periodTarget,
                nextPointFraction: harbor.nextPointFraction,
                waiting: !hub.isLive,
                warmUp: hub.currentBpm.flatMap { LiveSessionSummary.warmUp(bpm: Double($0), zones: programStore.zones) },
                comingUp: ComingUp.list(programStore.milestones(limit: 4), weekPoints: programStore.weekPoints,
                                        pointsPerMinute: hub.isLive ? summary.pointsPerMinute : 0, chestMinutesLeft: chestMinutesLeft)
            )
        }
    }

    // MARK: - Live

    private func startWatch() {
        guard !startingWatch else { return }
        liveMessage = nil
        startingWatch = true
        Task {
            let result = await watch.startWatchSession()
            switch result {
            case .started:
                LogHaptics.tick()
                waitForWatch()
            case .watchAppMissing:
                startingWatch = false
                liveMessage = "Install Stoke on your Watch from the Watch app on this iPhone, then try again."
            case .failed(let reason):
                startingWatch = false
                liveMessage = "Couldn't reach the Watch (\(reason)). Open Stoke on the Watch and tap Start."
            }
        }
    }

    /// The Watch accepted, but nothing has arrived yet. Stay in "starting" until it does, and say what to do if it doesn't.
    private func waitForWatch() {
        guard hub.sessionStartedAt == nil else { startingWatch = false; return }
        watchStartTimeout?.cancel()
        watchStartTimeout = Task { @MainActor in
            try? await Task.sleep(for: .seconds(25))
            guard !Task.isCancelled, startingWatch else { return }
            startingWatch = false
            liveMessage = "The Watch hasn't answered. Check that it's unlocked and nearby, or open Stoke on it and tap Start."
        }
    }

    /// The phone would lock itself in the middle of a workout and hide the numbers.
    private func keepScreenAwakeWhileLive() {
        UIApplication.shared.isIdleTimerDisabled = hub.sessionStartedAt != nil && scenePhase == .active
    }

    /// Minutes in the zones until the next chest, or nil once this week's are all earned.
    private var chestMinutesLeft: Double? {
        let minutes = programStore.currentWeekActivity.zoneMinutes
        guard minutes < HarborChest.zoneMinutesPerChest * Double(HarborChest.maxZoneChestsPerWeek) else { return nil }
        return HarborChest.zoneMinutesPerChest - minutes.truncatingRemainder(dividingBy: HarborChest.zoneMinutesPerChest)
    }

    private func sessionPoints(_ session: LiveHeartRateHub.FinishedSession) -> Double {
        let readings = hub.readings(from: session.start, to: session.end.addingTimeInterval(0.001))
        return HeartRateScoring.score(readings, zones: programStore.zones).points
    }

    private func sessionActivity(_ session: LiveHeartRateHub.FinishedSession) -> HarborActivity {
        let end = session.end.addingTimeInterval(0.001)
        return HarborActivity.detect(readings: hub.readings(from: session.start, to: end), strength: [], zones: programStore.zones, window: session.start..<max(end, session.start))
    }

    private func endSession() {
        watch.stopWatchSession()
        band.disconnect()
        hub.endSession()
        Task { await programStore.refresh(modelContext: modelContext) }
    }

    /// Every plank laid gets a tick; a finished build gets a toast.
    private func reactToPlanks(_ planks: Int) {
        defer { lastPlanks = planks }
        guard lastPlanks >= 0, planks > lastPlanks else { return }
        let projects = programStore.harbor.completedProjects
        if projects.count > lastProjects, let line = programStore.harbor.finishedLine {
            lastProjects = projects.count
            let harbor = programStore.harbor
            let moved = projects.last.map { $0.isHome ? harbor.residents(of: $0).joined(separator: " and ") : "" } ?? ""
            show(toast: moved.isEmpty ? line : line.replacingOccurrences(of: "2 people moved in.", with: "\(moved) moved in."))
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else if isLive {
            LogHaptics.tick()
        }
    }

    /// A first refresh can bring in several days at once; only today's is news.
    private func animalsArrived(from old: Int, to new: Int) {
        guard lastPlanks >= 0, new == old + 1, let newest = programStore.harbor.animals.last else { return }
        show(toast: "\(newest.name) moved in")
        LogHaptics.success()
    }

    private func show(toast text: String) {
        guard toast == nil else {
            // After a long gap there can be a pile of news. The recap has the full list.
            if toastQueue.count < 3 { toastQueue.append(text) }
            return
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { toast = text }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(text.count > 34 ? 4.2 : 2.6))
            withAnimation(.easeOut(duration: 0.25)) { toast = nil }
            guard !toastQueue.isEmpty else { return }
            try? await Task.sleep(for: .seconds(0.35))
            if toast == nil { show(toast: toastQueue.removeFirst()) }
        }
    }

    #if DEBUG
    private static var demoChestStartsOpen: Bool { DemoMode.isActive && DemoMode.screen == "chestOpen" }
    #else
    private static let demoChestStartsOpen = false
    #endif

    #if DEBUG
    private func openDemoScreen() {
        guard DemoMode.isActive, !showFounderPick else { return }
        if let screen = DemoMode.screen, screen != "fortress", screen != "move" { programStore.markFortressRevealed() }
        switch DemoMode.screen {
        case "fortress", "move": revealing = nil; programStore.markLandmarksRevealed(); showHarbor = true
        case "home": programStore.markLandmarksRevealed()
        case "homeStory": programStore.markLandmarksRevealed(); scrollTarget = "story"
        case "homeVisitor": programStore.markLandmarksRevealed(); scrollTarget = "visitor"
        case "homeQuests": programStore.markLandmarksRevealed(); scrollTarget = "quests"
        case "harbor": revealing = nil; programStore.markLandmarksRevealed(); showHarbor = true
        case "choose": revealing = nil; programStore.markLandmarksRevealed(); choosesBuild = true; showHarbor = true
        case "reveal": revealing = programStore.harbor.landmarks.last; showHarbor = true
        case "chest", "chestOpen": openingChests = Array(programStore.pendingChests.suffix(3))
        case "collection": programStore.markLandmarksRevealed(); showCollection = true
        case "profile": programStore.markLandmarksRevealed(); showProfile = true
        case "healthHelp": programStore.markLandmarksRevealed(); showHealthHelp = programStore.healthProblem != nil
        default: break
        }
    }
    #endif

    private func presentRevealIfDue() {
        guard !showHarbor, !showFounderPick, openingChests.isEmpty else { return }
        let pending = programStore.pendingLandmarkReveal
        guard pending != nil || programStore.fortressRevealPending || programStore.villageMovePending else { return }
        revealing = pending
        showHarbor = true
    }

    private func startHealthPoll() {
        healthPollTask?.cancel()
        healthPollTask = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(isLive ? 30 : 12))
                guard !Task.isCancelled, scenePhase == .active else { return }
                await programStore.refresh(modelContext: modelContext)
            }
        }
    }

    /// Shown once, after a long silence ends: the goal was eased while nothing was recorded, and why.
    private func welcomeBackCard(target: Int) -> some View {
        LedgerSection("Welcome back") {
            VStack(alignment: .leading, spacing: 10) {
                Text("No heart rate for a while, so nothing counted against you. Streak and harbor are safe. This week's goal is \(target), so it's winnable.")
                    .font(Logbook.text(14))
                    .foregroundStyle(Logbook.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Got it") { programStore.dismissComebackNotice() }
                    .buttonStyle(LogbookButtonStyle(kind: .text))
            }
        }
    }
}
