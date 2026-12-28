import SwiftUI

/// Start streaming heart rate: from the Stoke Watch app, or from any Bluetooth band (Garmin, Whoop, Polar, chest straps).
struct GoLiveCard: View {
    var starting: Bool
    var bandName: String?
    /// Without an Apple Watch, the band is the way to start.
    var hasWatch = true
    var message: String?
    let onWatch: () -> Void
    let onBand: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if hasWatch { watchButtons } else { bandButton }
            if let message {
                Text(message)
                    .font(Logbook.text(15))
                    .foregroundStyle(Logbook.signal)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var bandButton: some View {
        Button(action: onBand) {
            HStack(spacing: 8) {
                InkIconView(.band, size: 20, color: Logbook.paper, weight: 1.8)
                Text(bandName.map { "Start with \($0)" } ?? "Connect a band").lineLimit(2)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
        }
        .buttonStyle(LogbookButtonStyle(kind: .signal))
    }

    private var watchButtons: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(action: onWatch) {
                HStack(spacing: 8) {
                    if starting {
                        ProgressView().tint(.white)
                    } else {
                        InkIconView(.watch, size: 20, color: Logbook.paper, weight: 1.8)
                    }
                    Text(starting ? "Starting on your Watch…" : "Start workout")
                }
                .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(LogbookButtonStyle(kind: .signal))
            .disabled(starting)

            Button(action: onBand) {
                HStack(spacing: 8) {
                    InkIconView(.band, size: 20, color: Logbook.sea, weight: 1.8)
                    Text(bandName.map { "Or use \($0)" } ?? "Use a chest strap or band")
                        .lineLimit(2)
                    }
                .font(Logbook.text(16, .medium))
                .foregroundStyle(Logbook.sea)
                .frame(maxWidth: .infinity, minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}

/// One thing the workout is about to bring.
struct ComingUp: Equatable, Identifiable {
    var name: String
    /// Minutes at the current effort, or nil while nothing is being earned.
    var minutes: Double?
    var pointsToGo: Double

    var id: String { name }

    var detail: String {
        guard let minutes else { return "\(max(Int(pointsToGo.rounded(.up)), 1)) pts" }
        return minutes < 1 ? "under a minute" : "\(Int(minutes.rounded(.up))) min"
    }

    /// The soonest few things: what points bring, and the next chest, which comes from minutes in the zones.
    static func list(_ milestones: [HarborMilestone], weekPoints: Double, pointsPerMinute rate: Double, chestMinutesLeft: Double?, limit: Int = 3) -> [ComingUp] {
        let earning = rate > 0.05
        var list = milestones.map { ComingUp(name: $0.name, minutes: earning ? ($0.at - weekPoints) / rate : nil, pointsToGo: $0.at - weekPoints) }
        if let chestMinutesLeft, rate > 0.9 { list.append(ComingUp(name: "Chest", minutes: chestMinutesLeft, pointsToGo: chestMinutesLeft * rate)) }
        return Array(list.sorted { $0.pointsToGo < $1.pointsToGo }.prefix(limit))
    }
}

/// The live readout: heart rate, zone, what it's earning, and how close the next point is.
struct LiveSessionCard: View {
    var summary: LiveSessionSummary
    var sourceLabel: String
    var weekPoints: Int
    var periodTarget: Int
    /// Progress toward the next whole point, 0..<1.
    var nextPointFraction: Double
    var waiting: Bool
    /// Set until heart rate reaches the easy zone.
    var warmUp: LiveSessionSummary.WarmUp? = nil
    /// The next few things this workout will put on the island, soonest first.
    var comingUp: [ComingUp] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                LogLabel("Heart rate")
                Spacer()
                HStack(spacing: 5) {
                    Circle().fill(waiting ? Logbook.ropeDeep : Logbook.seafoam).frame(width: 7, height: 7)
                    Text(waiting ? "Waiting for \(sourceLabel)" : sourceLabel)
                        .font(Logbook.text(15, .semibold))
                        .foregroundStyle(waiting ? Logbook.ropeDeep : Logbook.seafoam)
                }
            }

            HStack(alignment: .lastTextBaseline, spacing: 10) {
                TabularNumerals(text: summary.bpm.map(String.init) ?? "––", size: 64)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                VStack(alignment: .leading, spacing: 2) {
                    LiveHeart(beating: summary.bpm != nil)
                    Text("bpm").font(Logbook.text(15)).foregroundStyle(Logbook.inkSoft)
                }
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(summary.band?.title ?? (waiting ? "–" : "Resting"))
                        .font(Logbook.heading(22))
                        .foregroundStyle(Logbook.ink)
                    Text(rateText)
                        .font(Logbook.figures(14))
                        .foregroundStyle(summary.pointsPerMinute > 0.05 ? Logbook.seafoam : Logbook.inkSoft)
                }
            }

            zoneScale

            if let warmUp, !waiting, summary.pointsPerMinute <= 0.05 {
                meter("Warming up", "\(warmUp.bpmToGo) bpm to Easy", fraction: warmUp.fraction, tint: Logbook.seafoam)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Next point")
                        .font(Logbook.text(15))
                        .foregroundStyle(Logbook.inkSoft)
                    Spacer()
                    if let seconds = LiveSessionSummary.secondsToNextPoint(fractionDone: nextPointFraction, pointsPerMinute: summary.pointsPerMinute) {
                        Text("\(seconds) s")
                            .font(Logbook.figures(15))
                            .foregroundStyle(Logbook.ink)
                    } else {
                        Text(waiting ? "waiting for heart rate" : "starts once your heart rate rises")
                            .font(Logbook.note(15))
                            .foregroundStyle(Logbook.inkSoft)
                    }
                }
                HarborProgressBar(fraction: nextPointFraction, tint: waiting ? Logbook.inkFaint : Logbook.seafoam, height: 8)
            }

            if let first = comingUp.first {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(first.name)
                            .font(Logbook.heading(20))
                            .foregroundStyle(Logbook.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Spacer()
                        Text(first.detail)
                            .font(Logbook.figures(17, .bold))
                            .foregroundStyle(Logbook.ink)
                    }
                    HarborProgressBar(fraction: 1 - min(first.pointsToGo / HarborKeepsakes.pointsEach, 1), tint: Logbook.rope, height: 12)
                    ForEach(comingUp.dropFirst()) { next in
                        HStack {
                            Text(next.name).foregroundStyle(Logbook.inkSoft).lineLimit(1)
                            Spacer()
                            Text(next.detail).font(Logbook.figures(15)).foregroundStyle(Logbook.inkSoft)
                        }
                        .font(Logbook.text(15))
                    }
                }
            }

            InkRule()
            HStack(spacing: 0) {
                entry(LiveSessionSummary.clockText(seconds: max(summary.sessionSeconds, summary.sessionMinutes * 60)), "")
                Spacer(minLength: 8)
                entry(LiveSessionSummary.pointsText(summary.sessionPoints), "now", tint: Logbook.seafoam)
                Spacer(minLength: 4)
                entry("\(weekPoints)", "of \(periodTarget)")
            }
            .font(Logbook.text(15))
        }
        .accessibilityElement(children: .combine)
    }

    private var rateText: String {
        let rate = summary.pointsPerMinute
        guard rate > 0.05 else { return waiting ? "–" : warmUp != nil ? "warming up" : "0 a minute" }
        let shown = rate >= 0.95 ? String(Int(rate.rounded())) : String(format: "%.1f", rate)
        return "+\(shown) a minute"
    }

    /// The five zones, with the current one filled in.
    private var zoneScale: some View {
        HStack(spacing: 3) {
            ForEach(LiveSessionSummary.Band.allCases, id: \.rawValue) { band in
                let active = summary.band == band
                VStack(spacing: 5) {
                    Capsule()
                        .fill(active ? Logbook.grass : Logbook.paperDeep)
                        .overlay { Capsule().strokeBorder(Logbook.ink, lineWidth: 1.5) }
                        .frame(height: 11)
                    Text(band.title)
                        .font(Logbook.text(14, active ? .bold : .regular))
                        .foregroundStyle(active ? Logbook.seafoam : Logbook.inkSoft)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            }
        }
        .transaction { $0.animation = nil }
        .accessibilityElement()
        .accessibilityLabel(summary.band.map { "Zone: \($0.title)" } ?? "No zone yet")
    }

    private func meter(_ title: String, _ detail: String, fraction: Double, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(Logbook.text(15)).foregroundStyle(Logbook.inkSoft)
                Spacer()
                Text(detail)
                    .font(Logbook.figures(15))
                    .foregroundStyle(Logbook.ink)
                    .contentTransition(.numericText())
            }
            HarborProgressBar(fraction: fraction, tint: tint, height: 8)
        }
    }

    private func entry(_ value: String, _ label: String, tint: Color = Logbook.ink) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(value).font(Logbook.figures(15)).foregroundStyle(tint)
                .contentTransition(.numericText())
            Text(label).foregroundStyle(Logbook.inkSoft)
        }
    }
}

/// What the session that just ended came to. Stays on Home until it's dismissed.
struct SessionRecapCard: View {
    var minutes: Int
    var points: Int
    /// Points still to go this week.
    var remaining: Int
    var nextLandmark: String
    var haul = SessionHaul()
    var onSeeIsland: (() -> Void)? = nil
    let onDone: () -> Void

    var body: some View {
        LedgerSection("Nice work") {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .lastTextBaseline, spacing: 8) {
                    Text("+\(points)")
                        .font(Logbook.display(44))
                        .foregroundStyle(Logbook.seafoam)
                    Text("\(points == 1 ? "point" : "points") in \(minutes) min")
                        .font(Logbook.text(15, .medium))
                        .foregroundStyle(Logbook.inkSoft)
                    Spacer(minLength: 0)
                }
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                // Once the goal's met the card above already says what's next.
                if remaining > 0 {
                    Text(line)
                        .font(Logbook.note(15))
                        .foregroundStyle(Logbook.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !haul.built.isEmpty || !haul.keepsakes.isEmpty || haul.chests > 0 {
                    VStack(alignment: .leading, spacing: 7) {
                        ForEach(Array(haul.built.prefix(12).enumerated()), id: \.offset) { _, name in
                            HStack(spacing: 10) {
                                InkIconView(.check, size: 15, color: Logbook.seafoam, weight: 2.4)
                                Text(name).font(Logbook.heading(18)).foregroundStyle(Logbook.ink)
                            }
                        }
                        if let extras {
                            Text(extras)
                                .font(Logbook.text(15))
                                .foregroundStyle(Logbook.inkSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.vertical, 4)
                    .accessibilityElement(children: .combine)
                }
                if let caught = haul.line {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        InkIconView(.fish, size: 18, color: Logbook.sea, weight: 1.8)
                            .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 4 }
                        Text(caught)
                            .font(Logbook.note(15))
                            .foregroundStyle(Logbook.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
                if !haul.newcomers.isEmpty {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        InkIconView(.villager, size: 18, color: Logbook.sea, weight: 1.8)
                            .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 4 }
                        Text(newcomers)
                            .font(Logbook.text(15, .medium))
                            .foregroundStyle(Logbook.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
                HStack(spacing: 16) {
                    if let onSeeIsland {
                        Button(action: onSeeIsland) {
                            Text("See your island").frame(maxWidth: .infinity, minHeight: 48)
                        }
                        .buttonStyle(LogbookButtonStyle(kind: .ink))
                    }
                    Button("Done", action: onDone)
                        .buttonStyle(LogbookButtonStyle(kind: .text))
                }
            }
        }
    }

    /// "Plus a hen, a lantern and 2 chests", kept to one short line.
    private var extras: String? {
        var parts = haul.keepsakes.prefix(5).map { $0.lowercased() }
        if haul.keepsakes.count > 5 { parts.append("\(haul.keepsakes.count - 5) more small things") }
        if haul.chests > 0 { parts.append(haul.chests == 1 ? "1 chest" : "\(haul.chests) chests") }
        guard let last = parts.popLast() else { return nil }
        let list = parts.isEmpty ? last : parts.joined(separator: ", ") + " and " + last
        return haul.built.isEmpty ? list.prefix(1).uppercased() + list.dropFirst() + "." : "Plus \(list)."
    }

    private var newcomers: String {
        let names = haul.newcomers
        switch names.count {
        case 1: return "\(names[0]) moved in."
        case 2: return "\(names[0]) and \(names[1]) moved in."
        default: return "\(names[0]), \(names[1]) and \(names.count - 2) more moved in."
        }
    }

    private var line: String {
        if points == 0 { return "An easy one. It still counts as showing up." }
        let planks = points == 1 ? "1 plank laid" : "\(points) planks laid"
        guard remaining > 0 else { return "\(planks). This week's goal is met." }
        return "\(planks). \(remaining) to go for the \(nextLandmark)."
    }
}

/// An ink heart that beats slowly while readings come in.
private struct LiveHeart: View {
    var beating: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20, paused: !beating || reduceMotion)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let beat = beating && !reduceMotion ? max(0, sin(t * 2 * .pi * 1.1)) : 0
            InkIconView(.heart, size: 18, color: Logbook.signal, weight: 2)
                .scaleEffect(1 + 0.12 * beat)
        }
    }
}

/// The harbor as the page's hero: the 3D island, then what's being built.
struct HarborCard: View {
    var harbor: HarborState
    var showsScene = true
    var sceneHeight: CGFloat = 190
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 14) {
                if showsScene {
                    HarborSceneView(state: harbor, style: .card)
                        .frame(height: sceneHeight)
                        .allowsHitTesting(false)
                        .overlay(alignment: .topLeading) { sharkTag }
                }
                BuildingNowRow(harbor: harbor)
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens your harbor")
    }

    @ViewBuilder private var sharkTag: some View {
        if harbor.sharks > 0 {
            HStack(spacing: 6) {
                InkIconView(.shark, size: 16, color: Logbook.paper, weight: 2)
                Text("\(harbor.sharks) \(harbor.sharks == 1 ? "shark" : "sharks") circling")
                    .font(Logbook.text(15, .semibold))
                    .foregroundStyle(Logbook.paper)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .islandChip(RoundedRectangle(cornerRadius: 14, style: .continuous), fill: Logbook.signal)
            .padding(14)
        }
    }
}

struct FortressRow: View {
    var fortress: HarborFortress
    /// On the island itself: no caption, and no arrow, because it doesn't lead anywhere.
    var compact = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                InkIconView(.tower, size: 20, color: Logbook.sea, weight: 1.8)
                    .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 4 }
                VStack(alignment: .leading, spacing: 1) {
                    LogLabel(fortress.level > 0 ? "Your fortress · level \(fortress.level)" : "Your fortress")
                    Text(fortress.current?.name ?? "Old foundations")
                        .font(Logbook.heading(20))
                        .foregroundStyle(Logbook.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                Spacer()
                if let next = fortress.next {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(min(Int(fortress.points.rounded(.down)), Int(next.points) - 1))")
                            .font(Logbook.display(26, relativeTo: .title2))
                            .foregroundStyle(Logbook.ink)
                            .contentTransition(.numericText(value: fortress.points))
                        Text("/\(Int(next.points))")
                            .font(Logbook.figures(14, .medium))
                            .foregroundStyle(Logbook.inkSoft)
                    }
                }
                if !compact { Chevron() }
            }
            if fortress.next != nil { InkGauge(fraction: fortress.fraction, tint: Logbook.seafoam, height: 12) }
            if !compact {
                Text(caption)
                    .font(Logbook.note(15))
                    .foregroundStyle(Logbook.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var caption: String {
        guard let next = fortress.next else { return "The grandest it can be." }
        return "\(fortress.pointsToGo) \(fortress.pointsToGo == 1 ? "point" : "points") to the \(next.name.lowercased())."
    }
}

/// What's going up right now, plank by plank.
struct BuildingNowRow: View {
    var harbor: HarborState
    /// This week's points and goal, for the raft in a shipwreck's camp.
    var weekPoints: Int = 0
    var weekGoal: Int = 0
    /// On the island itself: no caption, just the way to change what's built.
    var compact = false
    /// The player picked this one.
    var isPicked = false

    var body: some View {
        if harbor.isCampStage, let camp = harbor.camp {
            campBody(camp)
        } else {
            harborBody
        }
    }

    private var harborBody: some View {
        row(icon: .hammer, picture: harbor.order.picture(of: harbor.currentProject), label: label, name: harbor.currentProject.name,
            count: harbor.currentPlanks, of: harbor.currentProject.planks, fraction: harbor.projectFraction, caption: caption)
    }

    private var label: String {
        let project = harbor.currentProject
        if project.isRepair { return "Repair \(project.index + 1) of \(HarborState.repairCount)" }
        if let here = harbor.chapter { return "\(here.chapter.name) · \(here.step + 1) of \(HarborChapter.buildsEach)" }
        return project.kind == .homeUpgrade ? "Upgrading now" : "Building now"
    }

    @ViewBuilder private func campBody(_ camp: ShipwreckCamp) -> some View {
        let next = camp.nextStep
        let isRaft = next == .raft || next == nil
        let need = next.flatMap { ShipwreckCamp.thresholds[$0] }.map { Int($0) } ?? weekGoal
        let count = isRaft ? weekPoints : Int(camp.points.rounded(.down))
        row(icon: next?.icon ?? .raft, label: "Making camp", name: next.map(camp.name) ?? camp.name(.raft),
            count: min(count, need), of: need, fraction: isRaft ? camp.raftFraction : camp.stepFraction,
            caption: camp.caption(weekPoints: weekPoints, weekGoal: weekGoal))
    }

    private func row(icon: InkIcon, picture: HarborPicture? = nil, label: String, name: String, count: Int, of total: Int, fraction: Double, caption: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                if let picture {
                    BuildPicture(picture: picture, size: 46)
                        .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 24 }
                } else {
                    InkIconView(icon, size: 20, color: Logbook.ropeDeep, weight: 1.8)
                        .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 4 }
                }
                VStack(alignment: .leading, spacing: 1) {
                    LogLabel(label)
                    Text(name)
                        .font(Logbook.heading(20))
                        .foregroundStyle(Logbook.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                Spacer()
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("\(count)")
                        .font(Logbook.display(26, relativeTo: .title2))
                        .foregroundStyle(Logbook.ink)
                        .contentTransition(.numericText(value: Double(count)))
                    Text("/\(total)")
                        .font(Logbook.figures(14, .medium))
                        .foregroundStyle(Logbook.inkSoft)
                }
                if !compact { Chevron() }
            }
            InkGauge(fraction: fraction, tint: Logbook.rope, height: 12)
            if harbor.canChooseBuild, compact || !isPicked {
                Text(isPicked ? "Build something else" : "Choose what's built")
                    .font(Logbook.text(15, .semibold))
                    .foregroundStyle(Logbook.sea)
            }
            if !compact {
                Text(caption)
                    .font(Logbook.note(15))
                    .foregroundStyle(Logbook.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var caption: String {
        let toGo = harbor.planksToGo
        switch toGo {
        case 0: return "Done. Next job's on the slip."
        case 1: return "One plank to go."
        case 2...6: return "\(toGo) planks to go. Nearly there."
        default:
            let project = harbor.currentProject
            if project.isHome { return "\(toGo) planks to go. 2 people are waiting to move in." }
            if project.isRepair { return "\(toGo) planks to go. Every point mends a bit more." }
            if harbor.chapter != nil {
                let next = harbor.order.locate(project.index - HarborState.repairCount + HarborChapter.buildsEach).chapter
                return "\(toGo) planks to go. After this place: \(next.inline)."
            }
            return "\(toGo) planks to go. The crew's waiting."
        }
    }
}

/// Who turned up at the shore today, and what makes them stay.
struct VisitorRow: View {
    var harbor: HarborState
    var todayPoints: Double

    var body: some View {
        if let animal = harbor.visitor ?? harbor.animals.last {
            let waiting = harbor.visitor != nil
            HStack(spacing: 14) {
                AnimalPicture(animal: animal, size: 84)
                VStack(alignment: .leading, spacing: 4) {
                    LogLabel(waiting ? "New at the shore" : "Moved in today")
                    Text(animal.name)
                        .font(Logbook.heading(20))
                        .foregroundStyle(Logbook.ink)
                    if waiting {
                        InkGauge(fraction: min(todayPoints / HarborAnimal.pointsToStay, 1), tint: Logbook.seafoam, height: 12)
                        Text("\(max(Int((HarborAnimal.pointsToStay - todayPoints).rounded(.up)), 1)) points today, or a lift, and it stays.")
                            .font(Logbook.note(15))
                            .foregroundStyle(Logbook.inkSoft)
                    } else {
                        Text("Someone new comes tomorrow.")
                            .font(Logbook.note(15))
                            .foregroundStyle(Logbook.inkSoft)
                    }
                }
                Spacer(minLength: 0)
                Chevron()
            }
            .accessibilityElement(children: .combine)
        }
    }
}

struct AnimalPicture: View {
    let animal: HarborAnimal
    let size: CGFloat

    var body: some View {
        Image(animal.picture)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// The island's people at work: what they caught, what it was traded for, and who does what.
struct IslandLifeRow: View {
    var harbor: HarborState
    /// Set where the row opens and closes in place. Nil where tapping it goes somewhere.
    var isOpen: Bool?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("Stores")
                    .font(Logbook.heading(20))
                    .foregroundStyle(Logbook.ink)
                Spacer()
                Text(harbor.foodLine)
                    .font(Logbook.note(15))
                    .foregroundStyle(Logbook.inkSoft)
                Chevron().rotationEffect(.degrees(isOpen.map { $0 ? -90 : 90 } ?? 0))
            }
            StoresGauge(harbor: harbor)
            Text(harbor.needLine)
                .font(Logbook.text(15, .medium))
                .foregroundStyle(harbor.economy.closed > 0 ? Logbook.signal : Logbook.ink)
                .fixedSize(horizontal: false, vertical: true)
            if isOpen ?? true { details }
        }
        .accessibilityElement(children: .combine)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 0) {
                fact(.fish, Int(harbor.economy.caught), "caught this week")
                fact(.plank, harbor.economy.weekTradePlanks, "extra planks")
                fact(.villager, harbor.villagers, harbor.villagers == 1 ? "person" : "people")
            }
            if let line = harbor.momentumLine {
                Text("\(line). Every goal week in a row adds 10%, up to 50%. A miss takes back 20%.")
                    .font(Logbook.text(14, .medium))
                    .foregroundStyle(Logbook.seafoam)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !harbor.economy.works.isEmpty { works }
            Text(harbor.jobs.map { $0.role.title($0.count) }.joined(separator: ", "))
                .font(Logbook.text(14, .medium))
                .foregroundStyle(Logbook.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(harbor.economyLine)
                .font(Logbook.note(15))
                .foregroundStyle(Logbook.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// What the buildings do between them, one line a job.
    private var works: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("What your buildings do")
                .font(Logbook.text(14, .semibold))
                .foregroundStyle(Logbook.ink)
            ForEach(HarborWork.allCases.filter { harbor.economy.works[$0] > 0 }, id: \.rawValue) { work in
                let count = harbor.economy.works[work]
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    InkIconView(icon(work), size: 16, color: Logbook.sea, weight: 1.8)
                    Text("\(work.title): \(count) \(count == 1 ? "building" : "buildings"). \(work.total(count)).")
                        .font(Logbook.text(14))
                        .foregroundStyle(Logbook.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func icon(_ work: HarborWork) -> InkIcon {
        switch work {
        case .feeds: .fish
        case .keeps: .chest
        case .guards: .lookout
        case .cheers: .heart
        }
    }

    private func fact(_ icon: InkIcon, _ value: Int, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                InkIconView(icon, size: 18, color: Logbook.sea, weight: 1.8)
                Text("\(value)")
                    .font(Logbook.figures(20, .bold))
                    .foregroundStyle(Logbook.ink)
                    .contentTransition(.numericText(value: Double(value)))
            }
            Text(label)
                .font(Logbook.text(13))
                .foregroundStyle(Logbook.inkSoft)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.trailing, 6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Pick a Bluetooth heart-rate band. Garmin, Whoop, Polar and most chest straps broadcast the standard service.
struct BandPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    var monitor: BluetoothHeartRateMonitor

    /// Already connected, so "Connect" would be the wrong word.
    private var isSilent: Bool {
        switch monitor.state {
        case .notBroadcasting, .noContact: return true
        default: return false
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            LogLabel("Go live")
            Text("Connect a band")
                .font(Logbook.heading(28))
                .foregroundStyle(Logbook.ink)
            statusRow

            if monitor.hasSavedDevice, !monitor.isStreaming, let saved = monitor.savedDeviceName {
                Button {
                    monitor.reconnect()
                    dismiss()
                } label: {
                    Text(isSilent ? "Try again" : "Connect \(saved)").frame(maxWidth: .infinity, minHeight: 50)
                }
                .buttonStyle(LogbookButtonStyle(kind: .signal))
            }

            ScrollView {
                VStack(spacing: 0) {
                    ForEach(monitor.discovered) { device in
                        Button {
                            monitor.connect(device)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                InkIconView(.heart, size: 18, color: Logbook.signal)
                                Text(device.name).font(Logbook.text(16, .medium))
                                Spacer()
                                Text("Connect").font(Logbook.text(14, .semibold)).foregroundStyle(Logbook.sea)
                            }
                            .foregroundStyle(Logbook.ink)
                            .padding(.vertical, 14)
                            .overlay(alignment: .bottom) { InkRule() }
                        }
                        .buttonStyle(.plain)
                    }
                }
                VStack(alignment: .leading, spacing: 12) {
                    LogLabel("Not in the list?")
                    ForEach(HealthDevice.liveGuide, id: \.device) { guide in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(guide.device).font(Logbook.text(15, .semibold)).foregroundStyle(Logbook.ink)
                            Text(guide.how).font(Logbook.text(14)).foregroundStyle(Logbook.inkSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Text(StokeLegal.trademarkNote)
                        .font(Logbook.text(12))
                        .foregroundStyle(Logbook.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 14)
            }

            if monitor.hasSavedDevice {
                Button("Forget \(monitor.savedDeviceName ?? "band")") {
                    monitor.forget()
                }
                .buttonStyle(LogbookButtonStyle(kind: .text))
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(PaperBackground())
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.light)
        .onAppear { monitor.startScanning() }
        .onDisappear { monitor.stopScanning() }
    }

    @ViewBuilder private var statusRow: some View {
        HStack(spacing: 10) {
            switch monitor.state {
            case .off:
                InkIconView(.warning, size: 16, color: Logbook.signal)
                Text("Bluetooth is off. Turn it on in Control Center.")
            case .unauthorized:
                InkIconView(.warning, size: 16, color: Logbook.signal)
                Text("Stoke needs Bluetooth. Allow it in Settings.")
            case .streaming(let name):
                InkIconView(.check, size: 16, color: Logbook.seafoam, weight: 2.2)
                Text("Streaming from \(name)")
            case .connecting(let name), .waitingForBand(let name):
                ProgressView().tint(Logbook.ink)
                Text("Waiting for \(name)…")
            case .notBroadcasting(let name):
                InkIconView(.warning, size: 16, color: Logbook.signal)
                Text("\(name) is connected but isn't sending heart rate. Turn on its broadcast.")
                    .fixedSize(horizontal: false, vertical: true)
            case .noContact(let name):
                InkIconView(.warning, size: 16, color: Logbook.signal)
                Text("\(name) can't feel your skin. Tighten it a little.")
                    .fixedSize(horizontal: false, vertical: true)
            case .idle:
                ProgressView().tint(Logbook.ink)
                Text(monitor.discovered.isEmpty ? "Looking for bands…" : "Tap your band")
            }
        }
        .font(Logbook.text(14, .medium))
        .foregroundStyle(Logbook.ink)
    }
}

/// The stores, a block for every week of food they can hold. They empty by one when the week closes.
struct StoresGauge: View {
    var harbor: HarborState

    var body: some View {
        let need = max(harbor.economy.weeklyNeed, 1)
        let blocks = max(Int((Double(harbor.economy.capacity) / need).rounded()), 1)
        let each = Double(max(harbor.economy.capacity, 1)) / Double(blocks)
        HStack(spacing: 4) {
            ForEach(0..<blocks, id: \.self) { k in
                InkGauge(fraction: min(max(Double(harbor.fish) / each - Double(k), 0), 1), tint: harbor.economy.closed > 0 ? Logbook.signal : Logbook.sea, height: 12)
            }
        }
        .accessibilityHidden(true)
    }
}
