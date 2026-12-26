import SwiftUI

/// Full-bleed Clash-style camp: the whole screen IS the map. You pan the world, not a floating card.
struct CampSheetView: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var celebrating = false
    @State private var celebrationReset: Task<Void, Never>?
    @State private var liveRefreshTask: Task<Void, Never>?
    @State private var focus: CampFocus = .none
    /// Start slightly zoomed out so the crescent reads as one shore.
    @State private var mapScale: CGFloat = 0.72
    @State private var baseScale: CGFloat = 0.72
    @State private var mapOffset: CGSize = .zero
    @State private var dragOrigin: CGSize = .zero
    @State private var openingDrop: SurpriseDrop?
    @State private var crateBurst = false
    @State private var liveGainText: String?
    @State private var dripPips: [DripPip] = []
    @State private var autoToast: String?
    /// In-world first-spark ceremony (camera + flame + villagers).
    @State private var ignitionPulse = 0
    @State private var ceremonyVillagers: Int?
    @State private var didRunIgnition = false
    @State private var ceremonyWorld: CGSize = .zero
    @State private var ceremonyViewport: CGSize = .zero

    private struct DripPip: Identifiable, Equatable {
        let id = UUID()
        let isWood: Bool
        let amount: Int
    }

    private enum CampFocus: Equatable {
        case none
        case building(Int)
        case rank
        case project
    }

    var body: some View {
        let camp = programStore.settlement

        GeometryReader { geo in
            // Landscape cove — wider than tall so the beach reads as one composition.
            let landscape = geo.size.width >= geo.size.height
            // Wide world so pinch-out can frame the whole crescent.
            let world = landscape
                ? CGSize(width: geo.size.width * 1.85, height: geo.size.height * 1.55)
                : CGSize(width: geo.size.width * 1.95, height: geo.size.height * 1.70)

            ZStack {
                // Match bay water so pinch-out never shows a green letterbox frame.
                Color(red: 0.22, green: 0.52, blue: 0.58).ignoresSafeArea()

                SettlementSceneView(
                    buildings: camp.placedBuildings,
                    celebrate: celebrating,
                    style: .map,
                    look: camp.look,
                    villagers: ceremonyVillagers ?? camp.mapVillagers,
                    interactive: true,
                    ignitionPulse: ignitionPulse,
                    rebuildMarker: camp.mapRebuildMarker,
                    onSelectBuilding: { index in
                        handleBuildingTap(index, camp: camp)
                    },
                    onSelectNextPlot: {
                        withAnimation(.easeOut(duration: 0.2)) { focus = .project }
                    },
                    onSelectExtra: { _ in
                        // Fence/banner taps → project (what’s rising), not a confusing era panel.
                        withAnimation(.easeOut(duration: 0.2)) { focus = .project }
                    },
                    onGathererDeposit: { carryingWood in
                        handleGathererDeposit(carryingWood: carryingWood)
                    }
                )
                .frame(width: world.width, height: world.height)
                .scaleEffect(mapScale)
                .offset(mapOffset)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
                .gesture(mapDrag(world: world, viewport: geo.size))
                .simultaneousGesture(mapMagnify(world: world, viewport: geo.size))
                .onAppear {
                    ceremonyWorld = world
                    ceremonyViewport = geo.size
                }
                .onChange(of: geo.size) { _, newSize in
                    ceremonyViewport = newSize
                    ceremonyWorld = landscape
                        ? CGSize(width: newSize.width * 1.85, height: newSize.height * 1.55)
                        : CGSize(width: newSize.width * 1.95, height: newSize.height * 1.70)
                }

                // HUD respects the notch / Dynamic Island. Map stays full-bleed underneath.
                let topSafe = max(geo.safeAreaInsets.top, 54)
                let bottomSafe = max(geo.safeAreaInsets.bottom, 12)

                VStack(spacing: 0) {
                    clashTopBar(camp: camp)
                        .padding(.top, topSafe + 6)
                    Spacer(minLength: 0)
                }

                // Loot only when a crate is waiting — no Build/Train management chrome.
                if !camp.unopenedSurprises.isEmpty {
                    VStack(spacing: 14) {
                        sideTool(
                            glyph: .loot,
                            label: "Loot",
                            badge: "\(camp.unopenedSurprises.count)",
                            accent: Color(red: 0.55, green: 0.32, blue: 0.62),
                            shape: .round
                        ) {
                            if let drop = camp.unopenedSurprises.first {
                                startCrateOpen(drop)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.leading, 10)
                    .padding(.top, topSafe + 86)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }

                if focus != .none {
                    HStack {
                        Spacer(minLength: 0)
                        spectatorFocusPanel(camp: camp)
                            .frame(width: min(geo.size.width * 0.72, 300))
                            .padding(.trailing, 10)
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                    .padding(.top, topSafe + 78)
                    .padding(.bottom, bottomSafe + 110)
                }

                if let autoToast {
                    VStack {
                        Text(autoToast)
                            .font(StokeTheme.uiBold(14))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(StokeTheme.hudFill))
                            .overlay(Capsule().stroke(StokeTheme.emberTop.opacity(0.55), lineWidth: 1))
                        Spacer(minLength: 0)
                    }
                    .padding(.top, topSafe + 78)
                    .allowsHitTesting(false)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                // Bottom: rank badge + rebuild progress (spectator, not a command bar)
                VStack {
                    Spacer(minLength: 0)
                    spectatorBottomBar(camp: camp)
                        .padding(.bottom, bottomSafe + 4)
                }

                // Collector pips: +1 wood / +1 stone as gatherers deliver.
                VStack {
                    ForEach(dripPips) { pip in
                        HStack(spacing: 4) {
                            StokeGlyph(kind: pip.isWood ? .wood : .stone, size: 12, color: .white)
                            Text("+\(pip.amount)")
                                .monospacedDigit()
                        }
                        .font(StokeTheme.uiBold(12))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule().fill(pip.isWood ? StokeTheme.sageDeep : StokeTheme.ink).opacity(0.92)
                        )
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, topSafe + 78)
                .allowsHitTesting(false)
            }
        }
        .ignoresSafeArea()
        .statusBarHidden(false)
        .overlay {
            if let drop = openingDrop {
                CrateOpenOverlay(drop: drop, bursting: crateBurst) {
                    openingDrop = nil
                    crateBurst = false
                }
                .transition(.opacity)
                .zIndex(40)
            }
        }
        .onAppear {
            OrientationLock.lock(.landscape)
            programStore.settlement.clearStarterJustGranted()
            _ = programStore.settlement.claimGathererYield(days: programStore.currentPeriod.datesInPeriod())
            flashAutoProgressIfNeeded(camp: programStore.settlement)
            startLiveRefresh()
            Task { @MainActor in
                // Let landscape + scene size settle, then play the Shore Fire moment in-world.
                try? await Task.sleep(for: .milliseconds(280))
                runFirstSparkCeremonyIfNeeded(camp: programStore.settlement)
            }
        }
        .onDisappear {
            OrientationLock.lock(.portrait)
            celebrationReset?.cancel()
            liveRefreshTask?.cancel()
            liveRefreshTask = nil
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                startLiveRefresh()
            } else {
                liveRefreshTask?.cancel(); liveRefreshTask = nil
            }
        }
        .onChange(of: programStore.settlement.lastGain?.id) { _, _ in
            guard let gain = programStore.settlement.lastGain, gain.wood > 0 || gain.stone > 0 else { return }
            var parts: [String] = []
            if gain.wood > 0 { parts.append("+\(gain.wood)") }
            if gain.stone > 0 { parts.append("+\(gain.stone)") }
            liveGainText = parts.joined(separator: " / ")
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(2.2))
                liveGainText = nil
                programStore.settlement.clearLastGain()
            }
        }
    }

    private func startLiveRefresh() {
        liveRefreshTask?.cancel()
        liveRefreshTask = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(12))
                guard !Task.isCancelled, scenePhase == .active else { return }
                await programStore.refresh(modelContext: modelContext)
            }
        }
    }

    /// Gatherer reached the Hearth — bump supplies once for that trip (capped per day).
    private func handleGathererDeposit(carryingWood: Bool) {
        let gain = programStore.settlement.depositGathererTrip(carryingWood: carryingWood)
        guard gain.wood > 0 || gain.stone > 0 else { return }
        let pip = DripPip(isWood: gain.wood > 0, amount: max(gain.wood, gain.stone))
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            dripPips.append(pip)
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let pipID = pip.id
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation(.easeOut(duration: 0.25)) {
                dripPips.removeAll { $0.id == pipID }
            }
        }
    }

    private static let shoreFireCeremonySeenKey = "ftue.shoreFireCeremony.v1"

    /// First workout reward: focus the pit → ignite → smoke/warmth → villagers walk in → soft next peek.
    private func runFirstSparkCeremonyIfNeeded(camp: SettlementStore) {
        let defaults = UserDefaults.standard
        // Fresh spark, or one replay for installs that lit the fire before this FTUE shipped.
        let legacyReplay = camp.hearthLit
            && !defaults.bool(forKey: Self.shoreFireCeremonySeenKey)
            && camp.placedBuildings.count <= 2
        guard (camp.hearthJustLit || legacyReplay), !didRunIgnition else { return }
        didRunIgnition = true
        let world = ceremonyWorld
        let viewport = ceremonyViewport
        guard world.width > 8, viewport.width > 8 else {
            // Retry once after layout.
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(350))
                didRunIgnition = false
                runFirstSparkCeremonyIfNeeded(camp: camp)
            }
            return
        }

        // Empty yard first — fire catches, then neighbors walk in.
        ceremonyVillagers = 0
        focusCameraOnShoreFire(world: world, viewport: viewport)

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(650))
            ignitionPulse += 1
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()

            try? await Task.sleep(for: .milliseconds(900))
            ceremonyVillagers = max(camp.mapVillagers, 3)

            try? await Task.sleep(for: .milliseconds(1800))
            let peek = camp.nextMilestonePeek
            let note = peek.map { "Next: \($0.title)" } ?? "The cove is waking."
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                autoToast = note
            }
            UINotificationFeedbackGenerator().notificationOccurred(.success)

            try? await Task.sleep(for: .milliseconds(2400))
            withAnimation(.easeOut(duration: 0.25)) {
                if autoToast == note { autoToast = nil }
            }
            withAnimation(.easeInOut(duration: 0.9)) {
                mapScale = min(max(mapScale, 1.0), 1.15)
                baseScale = mapScale
                mapOffset = clampOffset(mapOffset, scale: mapScale, world: world, viewport: viewport)
                dragOrigin = mapOffset
            }
            ceremonyVillagers = nil
            defaults.set(true, forKey: Self.shoreFireCeremonySeenKey)
            camp.clearHearthJustLit()
        }
    }

    /// Pan + gentle zoom so the Shore Fire sits in the first meaningful frame.
    private func focusCameraOnShoreFire(world: CGSize, viewport: CGSize) {
        let plot = SettlementLayout.plots[0]
        let fire = CGPoint(x: world.width * plot.x, y: world.height * plot.y)
        let center = CGPoint(x: world.width * 0.5, y: world.height * 0.5)
        let targetScale: CGFloat = 1.42
        let raw = CGSize(
            width: (center.x - fire.x) * targetScale,
            height: (center.y - fire.y) * targetScale
        )
        withAnimation(.easeInOut(duration: 0.85)) {
            mapScale = targetScale
            baseScale = targetScale
            mapOffset = clampOffset(raw, scale: targetScale, world: world, viewport: viewport)
            dragOrigin = mapOffset
        }
    }

    /// Catch up progression silently, then let the player *discover* changes in the world.
    /// No unlock-list toasts — only the Shore Fire ceremony is allowed to feel loud.
    private func flashAutoProgressIfNeeded(camp: SettlementStore) {
        programStore.grantMidWeekPermitIfEarned()
        let before = camp.placedBuildings.count
        _ = camp.applyDueMilestones(forceSpark: camp.hearthLit || programStore.todayPoints >= 1)
        _ = camp.autoProgressCamp()
        let grew = camp.placedBuildings.count > before
        if grew {
            celebrating = true
            celebrationReset?.cancel()
            celebrationReset = Task { @MainActor in
                try? await Task.sleep(for: .seconds(1.1))
                celebrating = false
            }
        }
        // Quiet discovery — smoke, dock dust, garden flecks — not “you unlocked 4 things.”
        if !camp.hearthJustLit {
            playDiscoverySession(camp: camp)
        }
        camp.clearLastAutoNote()
        camp.clearLastChangedNote()
        camp.clearWeekMetCelebration()
        if let unopened = camp.unopenedSurprises.first, camp.starterJustGranted {
            startCrateOpen(unopened)
        }
    }

    /// Replay unseen ambient beats as place-aware FX. The world changes; the HUD stays quiet.
    private func playDiscoverySession(camp: SettlementStore) {
        let beats = camp.takeDiscoveryBeats(max: 3)
        guard !beats.isEmpty else { return }
        Task { @MainActor in
            for (i, beat) in beats.enumerated() {
                if i > 0 { try? await Task.sleep(for: .milliseconds(1100)) }
                camp.pulseDiscovery(kind: beat.kind)
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            }
        }
    }

    // MARK: - Gestures

    private func mapDrag(world: CGSize, viewport: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 2)
            .onChanged { value in
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) {
                    let next = CGSize(
                        width: dragOrigin.width + value.translation.width,
                        height: dragOrigin.height + value.translation.height
                    )
                    mapOffset = clampOffset(next, scale: mapScale, world: world, viewport: viewport)
                }
            }
            .onEnded { value in
                // Fling with predicted end — feels like Clash, not a stuck card
                let fling = CGSize(
                    width: dragOrigin.width + value.predictedEndTranslation.width,
                    height: dragOrigin.height + value.predictedEndTranslation.height
                )
                withAnimation(.interpolatingSpring(stiffness: 140, damping: 20)) {
                    mapOffset = clampOffset(fling, scale: mapScale, world: world, viewport: viewport)
                    dragOrigin = mapOffset
                }
            }
    }

    private func mapMagnify(world: CGSize, viewport: CGSize) -> some Gesture {
        MagnificationGesture()
            .onChanged { value in
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) {
                    mapScale = min(max(baseScale * value, 0.52), 1.85)
                    mapOffset = clampOffset(mapOffset, scale: mapScale, world: world, viewport: viewport)
                }
            }
            .onEnded { _ in
                withAnimation(.interpolatingSpring(stiffness: 160, damping: 22)) {
                    mapScale = min(max(mapScale, 0.52), 1.85)
                    baseScale = mapScale
                    mapOffset = clampOffset(mapOffset, scale: mapScale, world: world, viewport: viewport)
                    dragOrigin = mapOffset
                }
            }
    }

    /// Pan until you hit the edge of the village world — not a UI card floating on green.
    private func clampOffset(_ offset: CGSize, scale: CGFloat, world: CGSize, viewport: CGSize) -> CGSize {
        let scaledW = world.width * scale
        let scaledH = world.height * scale
        let maxX = max((scaledW - viewport.width) / 2, 0)
        let maxY = max((scaledH - viewport.height) / 2, 0)
        return CGSize(
            width: min(max(offset.width, -maxX), maxX),
            height: min(max(offset.height, -maxY), maxY)
        )
    }

    // MARK: - HUD

    private func clashTopBar(camp: SettlementStore) -> some View {
        let earned = Int(programStore.weekPoints.rounded())
        let target = programStore.periodTarget

        return HStack(alignment: .center, spacing: 6) {
            HStack(spacing: 6) {
                StokeWeekRing(
                    fraction: Double(programStore.weekCompletionPercent) / 100,
                    weekNumber: programStore.weekNumber,
                    size: 32
                )
                Text("Week \(programStore.weekNumber) · \(earned)/\(target)")
                    .font(StokeTheme.numeral(12))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Capsule().fill(StokeTheme.hudFill))
            .overlay(Capsule().stroke(StokeTheme.hudStroke, lineWidth: 1))
            .fixedSize(horizontal: true, vertical: false)
            .accessibilityLabel("Week \(programStore.weekNumber), \(earned) of \(target) points")

            // Stock is silent fuel — era + “what changed” is the spectator signal.
            Spacer(minLength: 4)

            Button {
                withAnimation(.easeOut(duration: 0.2)) { focus = .rank }
            } label: {
                rankBadge(stage: camp.stage, headline: camp.eraHeadline)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(camp.eraHeadline). \(camp.eraDetail)")

            Button { dismiss() } label: {
                StokeGlyph(kind: .close, size: 13, color: .white.opacity(0.9))
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(StokeTheme.hudFill))
                    .overlay(Circle().stroke(StokeTheme.hudStroke, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to Home")
        }
        .padding(.horizontal, 10)
    }

    private func rankBadge(stage: CampStage, headline: String) -> some View {
        VStack(alignment: .trailing, spacing: 0) {
            Text("Cove")
                .font(StokeTheme.ui(8))
                .foregroundStyle(.white.opacity(0.7))
            Text(headline)
                .font(StokeTheme.uiBold(11))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(StokeTheme.hudFill))
        .overlay(Capsule().stroke(StokeTheme.lakeLight.opacity(0.55), lineWidth: 1.2))
        .fixedSize()
        .accessibilityLabel("\(headline). \(stage.blurb)")
    }

    private func resourcePill(glyph: StokeGlyphKind, value: Int, tint: Color) -> some View {
        HStack(spacing: 3) {
            StokeGlyph(kind: glyph, size: 12, color: tint)
            Text(shortNumber(value))
                .font(StokeTheme.numeral(12))
                .monospacedDigit()
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Capsule().fill(StokeTheme.hudFill))
        .overlay(Capsule().stroke(StokeTheme.hudStroke, lineWidth: 1))
        .fixedSize()
        .contentTransition(.numericText())
        .animation(.snappy(duration: 0.35), value: value)
    }

    private func shortNumber(_ n: Int) -> String {
        if n >= 1_000_000 { return String(format: "%.1fM", Double(n) / 1_000_000) }
        if n >= 10_000 { return String(format: "%.1fK", Double(n) / 1_000) }
        return "\(n)"
    }

    private func sideTool(
        glyph: StokeGlyphKind,
        label: String,
        badge: String?,
        accent: Color,
        shape: StokeCampTool.ShapeKind,
        action: @escaping () -> Void
    ) -> some View {
        StokeCampTool(
            glyph: glyph,
            title: label,
            accent: accent,
            badge: badge,
            shape: shape
        ) {
            withAnimation(.easeOut(duration: 0.2)) { action() }
        }
    }

    /// Landscape: keep the map clear — home only. Rebuild progress floats over the plot (Clash-style).
    private func spectatorBottomBar(camp: SettlementStore) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Button { dismiss() } label: {
                HStack(spacing: 6) {
                    StokeGlyph(kind: .home, size: 14, color: .white)
                    Text("Home")
                        .font(StokeTheme.uiBold(13))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 12)
                .frame(height: 36)
                .background(
                    Capsule()
                        .fill(Color(red: 0.16, green: 0.28, blue: 0.34).opacity(0.92))
                )
                .overlay(
                    Capsule()
                        .stroke(Color(red: 0.55, green: 0.78, blue: 0.72).opacity(0.55), lineWidth: 1.2)
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Home")

            Spacer(minLength: 0)

            // Tiny era chip — tap for rank detail (not a giant farm progress slab).
            Button {
                withAnimation(.easeOut(duration: 0.2)) { focus = .rank }
            } label: {
                Text(camp.eraHeadline)
                    .font(StokeTheme.uiBold(12))
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.horizontal, 12)
                    .frame(height: 36)
                    .background(Capsule().fill(StokeTheme.hudFill.opacity(0.88)))
                    .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(camp.eraHeadline)
        }
        .padding(.horizontal, 12)
    }

    /// Read-only info — activity rebuilds; the player watches.
    @ViewBuilder
    private func spectatorFocusPanel(camp: SettlementStore) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Spacer(minLength: 0)
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { focus = .none }
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.white.opacity(0.12)))
                }
                .buttonStyle(.plain)
            }

            switch focus {
            case .none:
                EmptyView()
            case .building(let index):
                spectatorBuildingInfo(index: index, camp: camp)
            case .rank:
                spectatorRankInfo(camp: camp)
            case .project:
                spectatorProjectInfo(camp: camp)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(red: 0.10, green: 0.12, blue: 0.16).opacity(0.94))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.4), radius: 16, y: 6)
        )
    }

    private func spectatorBuildingInfo(index: Int, camp: SettlementStore) -> some View {
        guard index < camp.placedBuildings.count else { return AnyView(EmptyView()) }
        let kind = camp.placedBuildings[index]
        let level = camp.level(ofPlaced: index)
        let option = camp.upgradeOptions.first(where: {
            if case .building(let i) = $0.target { return i == index }
            return false
        })
        var progress: Double = 0
        if let option {
            let need = Double(option.cost.wood + option.cost.stone)
            if need > 0 {
                let have = Double(min(camp.woodOnHand, option.cost.wood) + min(camp.stoneOnHand, option.cost.stone))
                progress = min(have / need, 1)
            }
        }
        return AnyView(
            VStack(alignment: .leading, spacing: 8) {
                Text(kind.title)
                    .font(StokeTheme.display(22))
                    .foregroundStyle(.white)
                Text(index == 0
                     ? (camp.hearthLit ? "Shore Fire · Lv \(level)" : "Cold ash")
                     : "Lv \(level)")
                    .font(StokeTheme.ui(13))
                    .foregroundStyle(.white.opacity(0.75))
                Text(kind.blurb)
                    .font(StokeTheme.ui(13))
                    .foregroundStyle(.white.opacity(0.7))
                if let option {
                    Text("Next: Lv \(option.toLevel)")
                        .font(StokeTheme.uiBold(12))
                        .foregroundStyle(StokeTheme.emberTop)
                        .padding(.top, 4)
                    GeometryReader { bar in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.14))
                            Capsule().fill(StokeTheme.emberTop).frame(width: max(6, bar.size.width * progress))
                        }
                    }
                    .frame(height: 8)
                    Text(option.payoff)
                        .font(StokeTheme.ui(12))
                        .foregroundStyle(.white.opacity(0.65))
                }
            }
        )
    }

    private func spectatorRankInfo(camp: SettlementStore) -> some View {
        let next = CampStage.allCases.first { $0 > camp.stage }
        return VStack(alignment: .leading, spacing: 10) {
            Text(camp.eraHeadline)
                .font(StokeTheme.display(24))
                .foregroundStyle(.white)
            Text(camp.district.blurb)
                .font(StokeTheme.ui(13))
                .foregroundStyle(.white.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 6) {
                ForEach(CampStage.allCases, id: \.self) { step in
                    Circle()
                        .fill(camp.stage >= step ? Color(red: 0.85, green: 0.62, blue: 0.22) : Color.white.opacity(0.2))
                        .frame(width: 10, height: 10)
                }
            }
            .padding(.top, 4)
            if let next {
                Text("Keep moving — next shoreline era: \(next.coastalTitle).")
                    .font(StokeTheme.ui(12))
                    .foregroundStyle(.white.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("The cove stands as a coastal kingdom.")
                    .font(StokeTheme.ui(12))
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
    }

    private func spectatorProjectInfo(camp: SettlementStore) -> some View {
        let project = camp.activeProject
        return VStack(alignment: .leading, spacing: 10) {
            Text(project.title)
                .font(StokeTheme.display(22))
                .foregroundStyle(.white)
            Text(project.detail)
                .font(StokeTheme.ui(13))
                .foregroundStyle(.white.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
            if project.showsBar {
                GeometryReader { bar in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.14))
                        Capsule()
                            .fill(StokeTheme.emberTop)
                            .frame(width: max(8, bar.size.width * project.progress))
                    }
                }
                .frame(height: 10)
                Text("\(Int((project.progress * 100).rounded()))% — keeps rising while you move")
                    .font(StokeTheme.uiBold(12))
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
    }

    private func clashBuildPanel(camp: SettlementStore) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if camp.plotsFull {
                Text("Camp full")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
            } else {
                Text(camp.nextKind.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                HStack(spacing: 10) {
                    costChip(glyph: .wood, have: camp.woodOnHand, need: camp.nextCost.wood)
                    costChip(glyph: .stone, have: camp.stoneOnHand, need: camp.nextCost.stone)
                    if camp.permits > 0 {
                        Label("\(camp.permits) permit", systemImage: "hammer.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
                Button {
                    placeBuilding()
                } label: {
                    Label(camp.permits > 0 ? "Build" : "Need permit", systemImage: "arrow.up.circle.fill")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(camp.canBuildNext ? Color(red: 0.22, green: 0.72, blue: 0.42) : Color.white.opacity(0.15))
                        )
                }
                .buttonStyle(.plain)
                .disabled(!camp.canBuildNext)
            }
        }
    }

    private func clashUpgradePanel(_ option: UpgradeOption, camp: SettlementStore) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(option.title)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
            Text(option.payoff)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Current")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.4))
                    Text("Level \(max(option.fromLevel, 1))")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white.opacity(0.85))
                }
                Text("to")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.35))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Next")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.4))
                    Text("Level \(option.toLevel)")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color(red: 0.4, green: 0.9, blue: 0.55))
                }
            }

            HStack(spacing: 10) {
                costChip(glyph: .wood, have: camp.woodOnHand, need: option.cost.wood)
                costChip(glyph: .stone, have: camp.stoneOnHand, need: option.cost.stone)
            }

            if let block = option.block {
                Text(block.message)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.orange.opacity(0.9))
            }

            Button {
                buy(option)
            } label: {
                Label("Upgrade", systemImage: "arrow.up.circle.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(option.isReady ? Color(red: 0.22, green: 0.72, blue: 0.42) : Color.white.opacity(0.15))
                    )
            }
            .buttonStyle(.plain)
            .disabled(!option.isReady)
        }
    }

    private func costChip(glyph: StokeGlyphKind, have: Int, need: Int) -> some View {
        let ok = have >= need
        let tint = ok ? Color(red: 0.45, green: 0.9, blue: 0.55) : Color(red: 1, green: 0.45, blue: 0.4)
        return HStack(spacing: 4) {
            StokeGlyph(kind: glyph, size: 12, color: tint)
            Text(shortNumber(need))
                .font(StokeTheme.numeral(12))
                .monospacedDigit()
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(Capsule().fill(Color.white.opacity(0.08)))
    }

    // MARK: - Compact focus sheet (Clash info bar, not a modal wall)

    @ViewBuilder
    private func focusCard(camp: SettlementStore) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Spacer(minLength: 0)
                Capsule().fill(Color.black.opacity(0.18)).frame(width: 32, height: 4)
                Spacer(minLength: 0)
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { focus = .none }
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(StokeTheme.inkMuted)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.black.opacity(0.06)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close")
            }

            switch focus {
            case .none:
                EmptyView()
            case .building(let index):
                spectatorBuildingInfo(index: index, camp: camp)
            case .rank:
                spectatorRankInfo(camp: camp)
            case .project:
                spectatorProjectInfo(camp: camp)
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.97))
                .shadow(color: .black.opacity(0.25), radius: 14, y: 4)
        )
        .environment(\.colorScheme, .dark)
    }

    private func compactBuild(camp: SettlementStore) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if camp.plotsFull {
                Text("Camp full")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(StokeTheme.ink)
            } else {
                HStack(alignment: .center, spacing: 12) {
                    visualTile(
                        label: "Next",
                        locked: camp.nextBuildIsLocked || camp.permits == 0
                    ) {
                        BuildingArt(kind: camp.nextKind, index: camp.placedBuildings.count, level: 1)
                            .scaleEffect(0.85)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(camp.nextKind.title)
                            .font(.headline.weight(.bold))
                            .foregroundStyle(StokeTheme.ink)
                        HStack(spacing: 8) {
                            miniCost(.wood, camp.woodOnHand, camp.nextCost.wood)
                            miniCost(.stone, camp.stoneOnHand, camp.nextCost.stone)
                        }
                    }
                    Spacer(minLength: 0)
                }
                buildAction(camp: camp)
            }
        }
    }

    /// Clash-simple crew sheet: who you have, what they bring, one action.
    private func gatherersCard(camp: SettlementStore) -> some View {
        let snap = camp.benefits
        let rank = camp.level(of: .warriors)
        let trainOption = camp.upgradeOptions.first(where: {
            if case .extra(.warriors) = $0.target { return true }
            return false
        })
        let wallOption = camp.upgradeOptions.first(where: {
            if case .extra(.palisade) = $0.target { return true }
            return false
        })

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Crew")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                Spacer()
                if snap.raidPressure > 0 {
                    Label("\(snap.raidPressure)", systemImage: "exclamationmark.shield.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(StokeTheme.terracottaDeep)
                }
            }

            HStack(spacing: 18) {
                VStack(spacing: 2) {
                    Text("\(snap.population)")
                        .font(.largeTitle.weight(.bold).monospacedDigit())
                        .foregroundStyle(.white)
                    Text("people")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.65))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Label("+\(snap.securedWoodPerDay) wood", systemImage: "tree.fill")
                    Label("+\(snap.securedStonePerDay) stone", systemImage: "mountain.2.fill")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.9))
                Spacer(minLength: 0)
            }

            if let note = camp.lastRaidNote {
                Text(note)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(StokeTheme.terracottaDeep)
                    .lineLimit(2)
                    .onTapGesture { camp.dismissRaidNote() }
            }

            if snap.population == 0 {
                Text("Build a Crew Cabin to add people.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
            } else if let wallOption, camp.level(of: .palisade) == 0 {
                compactUpgrade(wallOption, camp: camp)
            } else if let option = trainOption {
                compactUpgrade(option, camp: camp)
            }
        }
    }

    private func compactUpgrade(_ option: UpgradeOption, camp: SettlementStore) -> some View {
        let locked = option.block != nil
        let isTrain = option.extra == .warriors
        let actionTitle: String = {
            if isTrain { return option.fromLevel == 0 ? "Train" : "Rank up" }
            return option.fromLevel == 0 ? "Build" : "Upgrade"
        }()
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                visualTile(label: option.fromLevel == 0 ? "Empty" : "Lv \(max(option.fromLevel, 1))", locked: false) {
                    previewArt(option, level: max(option.fromLevel, 1), placed: option.fromLevel > 0)
                }
                Image(systemName: "arrow.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white.opacity(0.45))
                visualTile(
                    label: option.fromLevel == 0 ? (isTrain ? "Trained" : "Built") : "Lv \(option.toLevel)",
                    locked: locked
                ) {
                    previewArt(option, level: option.toLevel, placed: true)
                }
                Spacer(minLength: 0)
            }

            HStack(alignment: .firstTextBaseline) {
                Text(option.fromLevel == 0 ? option.title : "\(option.title) Lv \(option.toLevel)")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                Spacer(minLength: 8)
                if !locked {
                    HStack(spacing: 8) {
                        if option.cost.wood > 0 {
                            miniCost(.wood, camp.woodOnHand, option.cost.wood)
                        }
                        if option.cost.stone > 0 {
                            miniCost(.stone, camp.stoneOnHand, option.cost.stone)
                        }
                    }
                }
            }

            if let block = option.block {
                Label(block.message, systemImage: "lock.fill")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.55))
            } else {
                Button {
                    buy(option)
                } label: {
                    Label(actionTitle, systemImage: isTrain ? "person.3.fill" : "hammer.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(option.affordable ? Color(red: 0.22, green: 0.72, blue: 0.42) : Color.white.opacity(0.15))
                        )
                }
                .buttonStyle(.plain)
                .disabled(!option.affordable)
            }
        }
    }

    private func visualTile<Content: View>(
        label: String,
        locked: Bool,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.72, green: 0.82, blue: 0.58).opacity(0.55),
                                Color(red: 0.62, green: 0.52, blue: 0.36).opacity(0.35),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                content()
                    .saturation(locked ? 0 : 1)
                    .opacity(locked ? 0.4 : 1)
                    .offset(y: 4)

                if locked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(8)
                        .background(Circle().fill(Color.black.opacity(0.55)))
                }
            }
            .frame(width: 88, height: 78)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.55), lineWidth: 1)
            )

            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundStyle(StokeTheme.inkMuted)
        }
    }

    @ViewBuilder
    private func previewArt(_ option: UpgradeOption, level: Int, placed: Bool) -> some View {
        if let kind = option.kind {
            if placed {
                BuildingArt(kind: kind, index: 0, level: level)
                    .scaleEffect(0.72 + 0.06 * CGFloat(max(level - 1, 0)))
            } else {
                Image(systemName: "plus")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(StokeTheme.inkMuted)
            }
        } else if option.extra == .palisade {
            if placed {
                PalisadeView(level: level, compact: true)
                    .frame(width: 70, height: 44)
                    .offset(y: 8)
            } else {
                Image(systemName: "plus")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(StokeTheme.inkMuted)
            }
        } else if option.extra == .banner {
            if placed {
                BannerView(level: level)
                    .scaleEffect(0.9)
            } else {
                Image(systemName: "plus")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(StokeTheme.inkMuted)
            }
        } else if option.extra == .warriors {
            Image(systemName: "person.3.fill")
                .font(.title2.weight(.bold))
                .foregroundStyle(lockedGathererTint(placed: placed, level: level))
        } else if placed {
            BannerView(level: level)
                .scaleEffect(0.9)
        } else {
            Image(systemName: "plus")
                .font(.title2.weight(.bold))
                .foregroundStyle(StokeTheme.inkMuted)
        }
    }

    private func lockedGathererTint(placed: Bool, level: Int) -> Color {
        placed ? StokeTheme.terracottaDeep : StokeTheme.inkMuted
    }

    private func miniCost(_ glyph: StokeGlyphKind, _ have: Int, _ need: Int) -> some View {
        let tint = have >= need ? StokeTheme.sageDeep : StokeTheme.terracottaDeep
        return HStack(spacing: 3) {
            StokeGlyph(kind: glyph, size: 11, color: tint)
            Text("\(have)/\(need)")
                .font(StokeTheme.numeral(12))
                .monospacedDigit()
        }
        .foregroundStyle(tint)
    }

    private func buildAction(camp: SettlementStore) -> some View {
        Group {
            if camp.canBuildNext {
                Button {
                    placeBuilding()
                } label: {
                    Label("Build \(camp.nextKind.title)", systemImage: "hammer.fill")
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                }
                .buttonStyle(.borderedProminent)
                .tint(StokeTheme.buttonFill)
            } else if camp.nextBuildIsLocked {
                Text("Raise Campfire to level \(CampUpgrades.campLevelNeeded(toPlace: camp.nextKind)) first.")
                    .font(.caption)
                    .foregroundStyle(StokeTheme.inkMuted)
            } else if camp.permits == 0 {
                Text("Hit your weekly goal to unlock this build.")
                    .font(.caption)
                    .foregroundStyle(StokeTheme.inkMuted)
            } else {
                Text("Need more wood or stone from a walk or workout.")
                    .font(.caption)
                    .foregroundStyle(StokeTheme.inkMuted)
            }
        }
    }

    private func handleBuildingTap(_ index: Int, camp: SettlementStore) {
        _ = camp
        withAnimation(.easeOut(duration: 0.2)) { focus = .building(index) }
    }

    private func placeBuilding() {
        guard programStore.settlement.buildNext() != nil else { return }
        celebrating = true
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(.easeOut(duration: 0.2)) { focus = .none }
        celebrationReset?.cancel()
        celebrationReset = Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.1))
            celebrating = false
        }
    }

    private func buy(_ option: UpgradeOption) {
        guard programStore.settlement.upgrade(option.target) else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(.easeOut(duration: 0.2)) { focus = .none }
    }

    private func startCrateOpen(_ drop: SurpriseDrop) {
        openingDrop = drop
        crateBurst = false
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(180))
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { crateBurst = true }
            _ = programStore.settlement.openSurprise(drop.id)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation(.easeOut(duration: 0.2)) {
                openingDrop = nil
                crateBurst = false
            }
        }
    }
}

// MARK: - Crate open

private struct CrateOpenOverlay: View {
    let drop: SurpriseDrop
    let bursting: Bool
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
                .onTapGesture(perform: onDismiss)
            VStack(spacing: 14) {
                Image(systemName: bursting ? "sparkles" : "shippingbox.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(bursting ? StokeTheme.emberTop : .white)
                    .scaleEffect(bursting ? 1.2 : 1)
                Text(bursting ? "+\(drop.kind.payout.wood) \(StokeTheme.timberName) · +\(drop.kind.payout.stone) \(StokeTheme.oreName)" : "Opening…")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
            }
            .padding(28)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.black.opacity(0.55)))
        }
    }
}
