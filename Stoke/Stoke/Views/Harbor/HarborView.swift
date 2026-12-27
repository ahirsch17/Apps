import SwiftUI

/// The harbor, full screen. Drag to turn it, pinch to zoom. When a week's goal is met the new landmark
/// rises out of the ground and gets its own reveal.
struct HarborView: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.dismiss) private var dismiss
    /// Landmark to reveal on open (a goal week the player hasn't seen yet).
    var reveal: HarborLandmark?
    /// Mid-workout nobody has a hand free: the reveal plays, then goes back to the live screen by itself.
    var stepsAside = false

    @State private var showingReveal = false
    @State private var flyTo: Int?
    /// Folded to begin with: people open this screen to look at the island.
    @State private var showsLife = false

    var body: some View {
        let harbor = programStore.harbor
        ZStack {
            HarborSceneView(state: harbor, style: .full, revealLandmark: flyTo)
                .ignoresSafeArea()

            VStack(spacing: 10) {
                topBar(harbor)
                if harbor.sharks > 0 {
                    sharkBanner(harbor)
                }
                Spacer()
                if !showingReveal {
                    VStack(alignment: .leading, spacing: 12) {
                        BuildingNowRow(harbor: harbor, weekPoints: Int(programStore.weekPoints.rounded(.down)), weekGoal: programStore.periodTarget)
                        if !harbor.isCampStage {
                            InkRule()
                            IslandLifeRow(harbor: harbor, isOpen: showsLife)
                                .opens { withAnimation(.easeOut(duration: 0.25)) { showsLife.toggle() } }
                                .accessibilityHint(showsLife ? "Hides the details" : "Shows who does what")
                        }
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
                }
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .preferredColorScheme(.light)
        .task {
            guard let reveal else { return }
            flyTo = reveal.index
            // The raft gets time to sail out and come back before the card covers it.
            try? await Task.sleep(for: .seconds(reveal.kind == .raft ? 6.5 : 2.2))
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { showingReveal = true }
            guard stepsAside, (try? await Task.sleep(for: .seconds(6))) != nil, showingReveal else { return }
            programStore.markLandmarksRevealed()
            dismiss()
        }
    }

    private func topBar(_ harbor: HarborState) -> some View {
        HStack(spacing: 8) {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Logbook.ink)
                    .frame(width: 44, height: 44)
                    .background(Logbook.paper, in: Circle())
            }
            .accessibilityLabel("Close harbor")
            Spacer()
            HStack(spacing: 14) {
                tally(.fish, "\(harbor.fish)", label: "fish")
                tally(.villager, "\(harbor.villagers)", label: "villagers")
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("\(Int(programStore.weekPoints.rounded(.down)))").font(Logbook.figures(15, .bold)).foregroundStyle(Logbook.ink)
                    Text("/\(programStore.nextMark ?? programStore.periodTarget) pts").font(Logbook.text(13)).foregroundStyle(Logbook.inkSoft)
                }
                .accessibilityElement(children: .combine)
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(Logbook.paper, in: Capsule())
        }
    }

    private func tally(_ icon: InkIcon, _ text: String, label: String) -> some View {
        HStack(spacing: 5) {
            InkIconView(icon, size: 16, weight: 1.8)
            Text(text).font(Logbook.figures(15, .bold)).foregroundStyle(Logbook.ink)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(text) \(label)")
    }

    private func sharkBanner(_ harbor: HarborState) -> some View {
        HStack(alignment: .top, spacing: 10) {
            InkIconView(.shark, size: 22, color: Logbook.paper, weight: 1.8)
            Text(Self.sharkLine(harbor.sharks, taking: Int((100 * (1 - harbor.fishRate / HarborState.fishRate(boats: harbor.economy.fishers, sharks: 0, founder: harbor.founder))).rounded())))
                .font(Logbook.text(14, .medium))
                .foregroundStyle(Logbook.paper)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Logbook.signal, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    static func sharkLine(_ sharks: Int, taking percent: Int = 50) -> String {
        let who = sharks == 1 ? "1 shark is" : "\(sharks) sharks are"
        let share = percent == 50 ? "Half the catch is lost" : "They're taking \(percent)% of the catch"
        return "\(who) circling. \(share). Make the weekly goal to drive them off."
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
                        rewardLine(.villager, "A second castaway aboard")
                        rewardLine(.anchor, "The village is yours to mend")
                    } else {
                        rewardLine(.lighthouse, landmark.wonder != nil ? "Part \(landmark.part) of \(HarborWonder.parts) raised" : "Landmark \(landmark.index + 1) raised")
                        rewardLine(.villager, "One more villager")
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
