import SwiftUI

/// The harbor, full screen. Drag to turn it, pinch to zoom, tap a building for its name. When a week's goal is met the new landmark
/// rises out of the ground and gets its own reveal.
struct HarborView: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.dismiss) private var dismiss
    /// Landmark to reveal on open (a goal week the player hasn't seen yet).
    var reveal: HarborLandmark?
    /// Mid-workout nobody has a hand free: the reveal plays, then goes back to the live screen by itself.
    var stepsAside = false
    /// Opens on the choice of what to build.
    var choosesBuild = false

    @State private var showingReveal = false
    @State private var flyTo: Int?
    /// Folded to begin with: people open this screen to look at the island.
    @State private var showsLife = false
    /// The panel starts as one slim strip, so the shore, the boats and the people are in view.
    @State private var showsPanel = false
    /// The camera is on the fortress and a new level is about to land.
    @State private var watchesFortress = false
    @State private var landedLevel: Int?
    /// The village is taking up its places on the street plan.
    @State private var isMoving = false
    @State private var showingChoice = false
    /// Goes up each time a build is picked, and the camera goes to look at its plot.
    @State private var siteVisits = 0

    var body: some View {
        let harbor = programStore.harbor
        ZStack {
            HarborSceneView(state: programStore.islandOnShow, style: .full, revealLandmark: flyTo, watchesFortress: watchesFortress, movesIn: programStore.villageMovePending, siteVisits: siteVisits)
                .ignoresSafeArea()

            VStack(spacing: 10) {
                topBar(harbor)
                if harbor.sharks > 0, !watchesFortress, !isMoving {
                    sharkBanner(harbor)
                }
                Spacer()
                if isMoving { moveNote.transition(.opacity) }
                if !showingReveal, !watchesFortress, !isMoving, !harbor.isCampStage, !showsPanel {
                    strip(harbor)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                if !showingReveal, !watchesFortress, !isMoving, harbor.isCampStage || showsPanel {
                    VStack(alignment: .leading, spacing: 12) {
                        if !harbor.isCampStage {
                            Button { withAnimation(.easeOut(duration: 0.25)) { showsPanel = false; showsLife = false } } label: {
                                HStack(spacing: 6) {
                                    Text("Show more of the island")
                                    Image(systemName: "chevron.down").font(.footnote.weight(.bold))
                                }
                                .font(Logbook.text(14, .semibold))
                                .foregroundStyle(Logbook.sea)
                                .frame(maxWidth: .infinity, minHeight: 32)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        if !harbor.isCampStage {
                            FortressRow(fortress: harbor.fortress, compact: true)
                            InkRule()
                        }
                        BuildingNowRow(harbor: harbor, weekPoints: Int(programStore.weekPoints.rounded(.down)), weekGoal: programStore.periodTarget, compact: true, isPicked: programStore.hasPickedBuild)
                            .opens { if harbor.canChooseBuild { showingChoice = true } }
                        if !harbor.isCampStage {
                            InkRule()
                            IslandLifeRow(harbor: harbor, isOpen: showsLife)
                                .opens { withAnimation(.easeOut(duration: 0.25)) { showsLife.toggle() } }
                                .accessibilityHint(showsLife ? "Hides the details" : "Shows who does what")
                        }
                        // Home already says what the week is for, so here it folds away with the rest.
                        if harbor.isCampStage || showsLife {
                            InkRule()
                            HStack(alignment: .firstTextBaseline) {
                                Text(harbor.isCampStage ? "Goal this week launches" : "Goal this week raises")
                                    .font(Logbook.text(14))
                                    .foregroundStyle(Logbook.inkSoft)
                                Spacer()
                                Text(harbor.thisWeekLandmarkBuilt ? (harbor.landmarks.last?.kind == .raft ? "Launched this week" : "Raised this week") : "The \(harbor.nextLandmark.name.lowercased())")
                                    .font(Logbook.heading(16))
                                    .foregroundStyle(harbor.thisWeekLandmarkBuilt ? Logbook.seafoam : Logbook.ink)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 18)
                    .padding(.bottom, 14)
                    .floatingPanel()
                    .transition(.opacity)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 10)

            if showingReveal, let reveal {
                LandmarkRevealView(landmark: reveal, harbor: harbor) {
                    programStore.markLandmarksRevealed()
                    withAnimation(.easeOut(duration: 0.3)) { showingReveal = false }
                    flyTo = nil
                    if programStore.fortressRevealPending { Task { await raiseFortress() } }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }

            if let landedLevel {
                FortressRevealView(level: landedLevel, fortress: harbor.fortress) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        self.landedLevel = nil
                        watchesFortress = false
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .preferredColorScheme(.light)
        .sheet(isPresented: $showingChoice) {
            BuildChoiceSheet { siteVisits += 1 }
                .presentationDetents([.fraction(0.72), .large])
        }
        .task {
            if programStore.villageMovePending { await moveVillage() }
            guard let reveal else {
                if programStore.fortressRevealPending { return await raiseFortress() }
                if choosesBuild, programStore.harbor.canChooseBuild { showingChoice = true }
                #if DEBUG
                if let pick = DemoMode.pick, let option = programStore.harbor.buildOptions.dropFirst(pick).first {
                    guard (try? await Task.sleep(for: .seconds(6))) != nil else { return }
                    programStore.build(option)
                    showingChoice = false
                    siteVisits += 1
                }
                #endif
                return
            }
            flyTo = reveal.index
            // The raft gets time to sail out and come back before the card covers it.
            try? await Task.sleep(for: .seconds(reveal.kind == .raft ? 6.5 : 2.2))
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { showingReveal = true }
            guard stepsAside, (try? await Task.sleep(for: .seconds(6))) != nil, showingReveal else { return }
            programStore.markLandmarksRevealed()
            guard programStore.fortressRevealPending else { return dismiss() }
            showingReveal = false
            flyTo = nil
            await raiseFortress()
        }
    }

    /// What's being built and how the stores stand, in one line each.
    private func strip(_ harbor: HarborState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                BuildPicture(picture: harbor.order.picture(of: harbor.currentProject), size: 44)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(harbor.currentProject.name)
                            .font(Logbook.heading(18))
                            .foregroundStyle(Logbook.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Spacer(minLength: 6)
                        Text("\(harbor.currentPlanks)/\(harbor.currentProject.planks)")
                            .font(Logbook.heading(17))
                            .foregroundStyle(Logbook.ink)
                    }
                    InkGauge(fraction: harbor.projectFraction, tint: Logbook.rope, height: 9)
                }
            }
            .opens { if harbor.canChooseBuild { showingChoice = true } else { siteVisits += 1 } }
            .accessibilityElement(children: .combine)
            .accessibilityHint(harbor.canChooseBuild ? "Choose what's built" : "Shows where it's going up")
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(harbor.economy.closed > 0 ? harbor.needLine : "Stores: \(harbor.foodLine)")
                        .font(Logbook.text(14, .medium))
                        .foregroundStyle(harbor.economy.closed > 0 ? Logbook.signal : Logbook.inkSoft)
                        .lineLimit(2)
                    StoresGauge(harbor: harbor)
                }
                Image(systemName: "chevron.up")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Logbook.ink)
                    .frame(width: 36, height: 36)
                    .background(Logbook.paperDeep, in: Circle())
            }
            .opens { withAnimation(.easeOut(duration: 0.25)) { showsPanel = true } }
            .accessibilityElement(children: .combine)
            .accessibilityHint("Shows the fortress, the stores and who does what")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .floatingPanel()
    }

    /// Everything they've built comes down in its new place, from the middle out.
    private func moveVillage() async {
        isMoving = true
        guard (try? await Task.sleep(for: .seconds(8))) != nil else { return }
        programStore.markVillageMoved()
        withAnimation(.easeOut(duration: 0.3)) { isMoving = false }
        if programStore.fortressRevealPending { try? await Task.sleep(for: .seconds(0.4)) }
    }

    private var moveNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Your village moved").font(Logbook.display(26, relativeTo: .title2)).foregroundStyle(Logbook.ink)
            Text("Streets, walls and a plot for everything. All you've built is still here.")
                .font(Logbook.text(15))
                .foregroundStyle(Logbook.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .floatingPanel()
        .accessibilityElement(children: .combine)
    }

    /// The camera flies in, the old fortress comes down, the new one lands, and then a card says what it is.
    private func raiseFortress() async {
        watchesFortress = true
        guard (try? await Task.sleep(for: .seconds(1.6))) != nil else { return }
        let level = programStore.harbor.fortress.level
        programStore.markFortressRevealed()
        guard (try? await Task.sleep(for: .seconds(2.9))) != nil else { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { landedLevel = level }
        guard stepsAside, (try? await Task.sleep(for: .seconds(5))) != nil else { return }
        dismiss()
    }

    /// Closing early counts as having seen it. Otherwise Home would open this screen straight back up.
    private func close() {
        if reveal != nil { programStore.markLandmarksRevealed() }
        if programStore.fortressRevealPending { programStore.markFortressRevealed() }
        if programStore.villageMovePending { programStore.markVillageMoved() }
        dismiss()
    }

    private func topBar(_ harbor: HarborState) -> some View {
        HStack(spacing: 8) {
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Logbook.ink)
                    .frame(width: 44, height: 44)
                    .islandChip(Circle())
            }
            .accessibilityLabel("Close harbor")
            Spacer()
            HStack(spacing: 14) {
                tally(.fish, "\(harbor.fish)", label: "fish")
                tally(.villager, "\(harbor.villagers)", label: harbor.villagers == 1 ? "villager" : "villagers")
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("\(Int(programStore.weekPoints.rounded(.down)))").font(Logbook.heading(17)).foregroundStyle(Logbook.ink)
                    Text("/\(programStore.nextMark ?? programStore.periodTarget) pts").font(Logbook.text(13)).foregroundStyle(Logbook.inkSoft)
                }
                .accessibilityElement(children: .combine)
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .islandChip(Capsule())
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }

    private func tally(_ icon: InkIcon, _ text: String, label: String) -> some View {
        HStack(spacing: 5) {
            InkIconView(icon, size: 16, weight: 1.8)
            Text(text).font(Logbook.heading(17)).foregroundStyle(Logbook.ink)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(text) \(label)")
    }

    private func sharkBanner(_ harbor: HarborState) -> some View {
        HStack(alignment: .center, spacing: 10) {
            InkIconView(.shark, size: 20, color: Logbook.paper, weight: 1.8)
            Text(Self.sharkLine(harbor.sharks, taking: Int((100 * (1 - harbor.fishRate / HarborState.fishRate(boats: harbor.economy.fishers, sharks: 0, founder: harbor.founder))).rounded())))
                .font(Logbook.text(13, .medium))
                .foregroundStyle(Logbook.paper)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .islandChip(RoundedRectangle(cornerRadius: 14, style: .continuous), fill: Logbook.signal)
    }

    static func sharkLine(_ sharks: Int, taking percent: Int = 50) -> String {
        let who = sharks == 1 ? "1 shark is" : "\(sharks) sharks are"
        let share = percent == 50 ? "Half the catch is lost" : "They're taking \(percent)% of the catch"
        return "\(who) circling. \(share). Make the weekly goal to drive them off."
    }
}

/// What just landed in the middle of the island, and what it takes to outgrow it.
struct FortressRevealView: View {
    let level: Int
    let fortress: HarborFortress
    let onDone: () -> Void

    @State private var appeared = false

    var body: some View {
        let stage = HarborFortress.levels[min(max(level, 1), HarborFortress.levels.count) - 1]
        VStack(spacing: 0) {
            Spacer()
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        LogLabel("Fortress upgraded", color: Logbook.seafoam)
                        Text(stage.name)
                            .font(Logbook.display(32, relativeTo: .title))
                            .foregroundStyle(Logbook.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    Stamp(top: "Level", main: "\(level)", color: Logbook.sea, size: 78, tilt: 10)
                        .scaleEffect(appeared ? 1 : 1.6)
                        .opacity(appeared ? 1 : 0)
                }
                Text(stage.line)
                    .font(Logbook.note(16))
                    .foregroundStyle(Logbook.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                if let next = fortress.next {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline) {
                            Text("Next: \(next.name)").font(Logbook.heading(16)).foregroundStyle(Logbook.ink)
                            Spacer()
                            Text("\(fortress.pointsToGo) points to go").font(Logbook.text(14)).foregroundStyle(Logbook.inkSoft)
                        }
                        InkGauge(fraction: fortress.fraction, tint: Logbook.seafoam, height: 12)
                    }
                    .accessibilityElement(children: .combine)
                }
                Button(action: onDone) {
                    Text("Back to the island").frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(LogbookButtonStyle(kind: .signal))
                .padding(.top, 4)
            }
            .padding(22)
            .floatingPanel(meetsBottomEdge: true)
        }
        .ignoresSafeArea(edges: .bottom)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.55).delay(0.35)) { appeared = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { LogHaptics.thunk() }
        }
    }
}

/// The weekly payoff: the new landmark's name and what it gives the harbor, as a log entry.
struct LandmarkRevealView: View {
    let landmark: HarborLandmark
    let harbor: HarborState
    let onDone: () -> Void

    @State private var appeared = false

    private var isRaft: Bool { landmark.kind == .raft }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        LogLabel(isRaft ? "Week one's goal met" : "Week's goal met", color: Logbook.seafoam)
                        Text(isRaft ? "The \(landmark.name.lowercased()) is back" : "The \(landmark.name.lowercased()) is up")
                            .font(Logbook.display(32, relativeTo: .title))
                            .foregroundStyle(Logbook.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    Stamp(top: isRaft ? "Launched" : "Landmark", main: isRaft ? "Wk 1" : landmark.wonder != nil ? "\(landmark.part) of \(HarborWonder.parts)" : "No. \(landmark.index + 1)", color: Logbook.sea, size: 78, tilt: 10)
                        .scaleEffect(appeared ? 1 : 1.6)
                        .opacity(appeared ? 1 : 0)
                }
                Text(landmark.line)
                    .font(Logbook.note(16))
                    .foregroundStyle(Logbook.inkSoft)
                VStack(spacing: 0) {
                    if isRaft {
                        rewardLine(.fish, "First catch: \(Int(ShipwreckCamp.firstCatch)) fish")
                        rewardLine(.villager, "\(HarborFolk.name(1)) came back aboard")
                        rewardLine(.anchor, "The village is yours to mend")
                    } else {
                        rewardLine(.lighthouse, landmark.wonder != nil ? "Part \(landmark.part) of \(HarborWonder.parts) raised" : "Landmark \(landmark.index + 1) raised")
                        rewardLine(.villager, "\(harbor.newestFolk.last ?? "One more villager") moved in")
                        if let momentum = harbor.momentumLine { rewardLine(.plank, momentum) }
                        if harbor.sharks == 0 {
                            rewardLine(.shark, "No sharks in the bay")
                        }
                    }
                }
                Button(action: onDone) {
                    Text("Back to the island").frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(LogbookButtonStyle(kind: .signal))
                .padding(.top, 4)
            }
            .padding(22)
            .floatingPanel(meetsBottomEdge: true)
        }
        .ignoresSafeArea(edges: .bottom)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.55).delay(0.35)) { appeared = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { LogHaptics.thunk() }
        }
    }

    private func rewardLine(_ icon: InkIcon, _ text: String) -> some View {
        HStack(spacing: 12) {
            InkIconView(icon, size: 20, color: Logbook.ink, weight: 1.6)
            Text(text).font(Logbook.text(15)).foregroundStyle(Logbook.ink)
            Spacer()
            InkIconView(.check, size: 16, color: Logbook.seafoam, weight: 2.2)
        }
        .padding(.vertical, 9)
        .overlay(alignment: .bottom) { InkRule() }
        .accessibilityElement(children: .combine)
    }
}
