import SwiftUI
import UIKit

enum SettlementSceneStyle: Equatable {
    /// Full-width scene with its own rounded corners. Used on the camp sheet and shared image.
    case card
    /// Square scene meant to be clipped to a circle. Used as the centre of the Home ring.
    case porthole
    /// Big pannable camp map. No chrome; fills its parent.
    case map
}

/// The camp itself. Buildings sit on fixed plots and pop in with a spring and a dust burst when built.
struct SettlementSceneView: View {
    /// Index 0 is always the campfire.
    let buildings: [BuildingKind]
    /// True only while the newest building is being celebrated.
    var celebrate = false
    var style: SettlementSceneStyle = .card
    /// Levels, fence, banner, and settlement stage.
    var look = CampLook()
    /// Live sweat crumbs (planks/torches) drawn while a workout is feeding points.
    var liveBits: [LiveBuildBit] = []
    /// Gatherers walking the yard (Clash-style life).
    var villagers = 0
    /// When true, tapping a building, the next empty plot, fence, or banner reports back.
    var interactive = false
    /// Bumped to play the first Shore Fire ignition in SpriteKit.
    var ignitionPulse = 0
    /// Clash-style rebuild bar above a plot (nil = nothing in progress).
    var rebuildMarker: (plotIndex: Int, progress: Double, title: String)? = nil
    var onSelectBuilding: ((Int) -> Void)? = nil
    var onSelectNextPlot: (() -> Void)? = nil
    var onSelectExtra: ((CampExtra) -> Void)? = nil
    /// Fired when a gatherer drops haul at the Lodge door (or supply pad).
    var onGathererDeposit: ((Bool) -> Void)? = nil

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Buildings are drawn smaller inside the round porthole so a full camp fits without overlapping.
    private static let portholeScale: CGFloat = 0.78
    /// Art frame height, used to put a scaled building's visual centre on its plot.
    private static let artHeight: CGFloat = 56

    private var buildingScale: CGFloat {
        switch style {
        case .porthole: return Self.portholeScale
        case .card: return 1
        // Full-bleed map: buildings read clearly when you pan across the village.
        case .map: return 1.45
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                CampSpriteHost(
                    buildings: buildings,
                    celebrate: celebrate,
                    style: style,
                    look: look,
                    villagers: villagers,
                    interactive: interactive,
                    ignitionPulse: ignitionPulse,
                    onSelectBuilding: onSelectBuilding,
                    onSelectNextPlot: onSelectNextPlot,
                    onSelectExtra: onSelectExtra,
                    onGathererDeposit: onGathererDeposit
                )
                .frame(width: size.width, height: size.height)

                // Level badges on the full camp map only — they clutter the Home porthole into "slop."
                if style != .porthole {
                    ForEach(Array(buildings.enumerated()), id: \.offset) { index, kind in
                        if look.level(at: index) > 1 {
                            let anchor = point(for: index, in: size)
                            let scale = buildingScale
                            LevelBadge(
                                level: look.level(at: index),
                                isMax: look.level(at: index) >= CampUpgrades.maxLevel(of: kind),
                                compact: false
                            )
                            .position(x: anchor.x + 26 * scale, y: anchor.y + 10 * scale)
                            .allowsHitTesting(false)
                        }
                    }
                }

                // Clash-style rebuild bar floating above the active plot.
                if style == .map, let marker = rebuildMarker {
                    let anchor = point(for: marker.plotIndex, in: size)
                    CoveRebuildBar(title: marker.title, progress: marker.progress)
                        .position(x: anchor.x, y: anchor.y - 52 * buildingScale)
                        .allowsHitTesting(false)
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }
            }
            .frame(width: size.width, height: size.height)
            .clipShape(RoundedRectangle(cornerRadius: style == .card ? 22 : 0, style: .continuous))
        }
        .frame(height: style == .card ? 260 : nil)
        .animation(
            reduceMotion ? nil : .spring(response: 0.55, dampingFraction: 0.62),
            value: buildings.count
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
        .accessibilityHint(interactive ? "Double tap a building to see how it’s rising from your week." : "")
    }

    @ViewBuilder
    private func nextPlotMarker(in size: CGSize) -> some View {
        let index = buildings.count
        let anchor = point(for: index, in: size)
        ZStack {
            Circle()
                .strokeBorder(StokeTheme.terracotta.opacity(0.55), style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                .frame(width: 44, height: 44)
            Image(systemName: "plus")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(StokeTheme.terracottaDeep.opacity(0.8))
        }
        .position(anchor)
        .zIndex(plot(for: index).y)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func tapLayer(in size: CGSize) -> some View {
        ZStack {
            ForEach(Array(buildings.enumerated()), id: \.offset) { index, kind in
                Button {
                    onSelectBuilding?(index)
                } label: {
                    Color.clear
                        .frame(width: 64, height: 64)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(point(for: index, in: size))
                .zIndex(10)
                .accessibilityLabel("\(kind.title), level \(look.level(at: index))")
                .accessibilityHint("Shows upgrade options")
            }

            if buildings.count < SettlementLayout.plots.count {
                Button {
                    onSelectNextPlot?()
                } label: {
                    Color.clear
                        .frame(width: 64, height: 64)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(point(for: buildings.count, in: size))
                .zIndex(10)
                .accessibilityLabel("Empty plot")
                .accessibilityHint("Build the next structure")
            }

            // Hit area matches the square wall footprint.
            if style != .porthole, look.palisade > 0 || buildings.contains(.shelter) {
                let yard = CampYardLayout.rect(in: size)
                Button {
                    onSelectExtra?(.palisade)
                } label: {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .strokeBorder(Color.clear, lineWidth: 36)
                        .frame(width: yard.width + 24, height: yard.height + 24)
                        .contentShape(RoundedRectangle(cornerRadius: 4).stroke(lineWidth: 36))
                }
                .buttonStyle(.plain)
                .position(x: yard.midX, y: yard.midY)
                .zIndex(11)
                .accessibilityLabel("Palisade")
                .accessibilityHint("Shows wall upgrade")
            } else if look.palisade > 0 {
                Button {
                    onSelectExtra?(.palisade)
                } label: {
                    Color.clear
                        .frame(width: size.width * 0.7, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(x: size.width * 0.5, y: size.height - 28)
                .zIndex(11)
                .accessibilityLabel("Palisade")
                .accessibilityHint("Shows fence upgrade")
            }

            if look.banner > 0 {
                Button {
                    onSelectExtra?(.banner)
                } label: {
                    Color.clear
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(
                    x: size.width * 0.58,
                    y: size.height * 0.56
                )
                .zIndex(11)
                .accessibilityLabel("Banner")
                .accessibilityHint("Shows banner upgrade")
            }
        }
    }

    private func plot(for index: Int) -> SettlementPlot {
        let plots = style == .porthole ? SettlementLayout.portholePlots : SettlementLayout.plots
        return plots[min(index, plots.count - 1)]
    }

    private func point(for index: Int, in size: CGSize) -> CGPoint {
        let plot = plot(for: index)
        switch style {
        case .card:
            return CGPoint(x: size.width * plot.x, y: size.height * plot.y - 28)
        case .map:
            // Match CampScene planting — feet on sand, bar floats just above the roof.
            return CGPoint(x: size.width * plot.x, y: size.height * plot.y - 8)
        case .porthole:
            // Scaling anchors at the bottom, so the visual centre sits lower than the frame centre.
            let lift = Self.artHeight * (1 - Self.portholeScale) / 2
            return CGPoint(x: size.width * plot.x, y: size.height * plot.y - lift)
        }
    }

    /// Stand at the Lodge door (or a supply pad by Shelter). Never under the Hearth.
    private func dropOffPoint(in size: CGSize) -> CGPoint {
        let foot: CGFloat = style == .map ? 16 : 12
        if let i = buildings.firstIndex(of: .lodge) {
            let p = point(for: i, in: size)
            return CGPoint(x: p.x, y: p.y + foot)
        }
        if let i = buildings.firstIndex(of: .farm) {
            let p = point(for: i, in: size)
            return CGPoint(x: p.x, y: p.y + foot)
        }
        if let i = buildings.firstIndex(of: .shelter) {
            let p = point(for: i, in: size)
            return CGPoint(x: p.x + 16, y: p.y + foot * 0.7)
        }
        // Pre-shelter: a pad in front of the fire, not on it.
        let fire = point(for: 0, in: size)
        return CGPoint(x: fire.x, y: fire.y + foot + 6)
    }

    private var accessibilitySummary: String {
        let count = buildings.count - 1
        let stage = look.stage.title
        if count == 0 { return "Your \(stage.lowercased()). Just the campfire so far." }
        return "Your \(stage.lowercased()). \(count) \(count == 1 ? "building" : "buildings") standing."
    }
}

/// A plank or torch that appears on screen while a workout is actively earning.
struct LiveBuildBit: Identifiable, Equatable {
    enum Kind { case plank, torch }
    let id: UUID
    let kind: Kind
    /// Scene-relative position 0…1.
    let x: Double
    let y: Double
}

private struct LiveBuildBitView: View {
    let bit: LiveBuildBit
    @State private var rise = false

    var body: some View {
        Group {
            switch bit.kind {
            case .plank:
                Capsule()
                    .fill(Color(red: 0.55, green: 0.38, blue: 0.22))
                    .frame(width: 22, height: 6)
                    .rotationEffect(.degrees(-18))
            case .torch:
                ZStack {
                    Capsule()
                        .fill(Color(red: 0.4, green: 0.28, blue: 0.16))
                        .frame(width: 4, height: 16)
                    Circle()
                        .fill(Color(red: 1.0, green: 0.7, blue: 0.25))
                        .frame(width: 10, height: 10)
                        .offset(y: -10)
                        .shadow(color: Color.orange.opacity(0.7), radius: 4)
                }
            }
        }
        .opacity(rise ? 0 : 1)
        .offset(y: rise ? -28 : 0)
        .onAppear {
            withAnimation(.easeOut(duration: 1.1)) { rise = true }
        }
        .allowsHitTesting(false)
    }
}

private struct CampSmoke: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 12.0, paused: reduceMotion)) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    let phase = t * (0.35 + Double(i) * 0.08) + Double(i)
                    Circle()
                        .fill(Color.white.opacity(0.22 - Double(i) * 0.04))
                        .frame(width: 10 + CGFloat(i) * 4, height: 10 + CGFloat(i) * 4)
                        .blur(radius: 2)
                        .offset(
                            x: CGFloat(sin(phase) * 4),
                            y: -CGFloat(i) * 10 - CGFloat((phase * 8).truncatingRemainder(dividingBy: 18))
                        )
                }
            }
            .frame(width: 36, height: 44)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}


private struct BuildingView: View {
    let kind: BuildingKind
    let index: Int
    let celebrate: Bool
    var scale: CGFloat = 1
    var level = 1

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var burst: Double = 0

    private var isMaxed: Bool { level >= CampUpgrades.maxLevel(of: kind) }

    /// Tent/houses grow clearly; the fire stays a small hearth.
    private var levelScale: CGFloat {
        switch kind {
        case .campfire: return 0.92 + 0.02 * CGFloat(level - 1)
        case .shelter: return 1.15 + 0.10 * CGFloat(level - 1)
        case .lodge: return 1.12 + 0.08 * CGFloat(level - 1)
        default: return 1.05 + 0.10 * CGFloat(level - 1)
        }
    }

    var body: some View {
        BuildingArt(kind: kind, index: index, level: level)
            // Buildings grow with level. Campfire barely scales so it never dwarfs the tent.
            .scaleEffect(scale * levelScale, anchor: .bottom)
            .shadow(color: isMaxed && level > 1 ? Color(red: 1, green: 0.85, blue: 0.4).opacity(0.55) : .clear, radius: 4)
            .overlay {
                if burst > 0, burst < 1 {
                    BuildBurst(progress: burst)
                }
            }
            .onAppear {
                if celebrate { playBurst() }
            }
            .onChange(of: celebrate) { _, isOn in
                if isOn { playBurst() }
            }
            .accessibilityHidden(true)
    }

    private func playBurst() {
        guard !reduceMotion else { return }
        burst = 0.001
        withAnimation(.easeOut(duration: 0.9)) {
            burst = 1
        }
    }
}

/// A ring and a few dust specks that spread out once and fade.
private struct BuildBurst: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.9), lineWidth: 3)
                .frame(width: 44, height: 44)
                .scaleEffect(0.5 + 1.3 * progress)
                .opacity(1 - progress)

            ForEach(0..<6, id: \.self) { i in
                let angle = Double(i) / 6.0 * 2 * .pi
                Circle()
                    .fill(Color(red: 0.99, green: 0.9, blue: 0.62))
                    .frame(width: 6, height: 6)
                    .offset(
                        x: CGFloat(cos(angle)) * 34 * progress,
                        y: CGFloat(sin(angle)) * 16 * progress - 4 * progress
                    )
                    .opacity(1 - progress)
            }
        }
        .allowsHitTesting(false)
    }
}

/// Soft painted dirt under a building so sprites share the same ground as the yard.
private struct PlotFoundation: View {
    var scale: CGFloat = 1

    var body: some View {
        let w = 64 * scale
        let h = 28 * scale
        ZStack {
            Ellipse()
                .fill(Color.black.opacity(0.22))
                .frame(width: w * 1.05, height: h * 0.85)
                .offset(y: 2)
                .blur(radius: 2)

            if UIImage(named: "camp_dirt") != nil {
                Image("camp_dirt")
                    .resizable()
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipShape(Ellipse())
                    .overlay(
                        Ellipse()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(red: 0.72, green: 0.56, blue: 0.36).opacity(0.15),
                                        Color.black.opacity(0.18),
                                    ],
                                    center: .center,
                                    startRadius: 4,
                                    endRadius: w * 0.55
                                )
                            )
                    )
                    .overlay(
                        Ellipse()
                            .strokeBorder(Color(red: 0.42, green: 0.32, blue: 0.22).opacity(0.35), lineWidth: 1.2)
                    )
            } else {
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.78, green: 0.62, blue: 0.42),
                                Color(red: 0.55, green: 0.42, blue: 0.28),
                            ],
                            center: .center,
                            startRadius: 2,
                            endRadius: w * 0.5
                        )
                    )
                    .frame(width: w, height: h)
            }
        }
        .frame(width: w, height: h)
        .allowsHitTesting(false)
    }
}


/// Shared yard geometry — dirt + pole ring share this rect.
enum CampYardLayout {
    static let minX: CGFloat = 0.17
    static let maxX: CGFloat = 0.83
    static let minY: CGFloat = 0.50
    static let maxY: CGFloat = 0.85

    static func rect(in size: CGSize) -> CGRect {
        CGRect(
            x: size.width * minX,
            y: size.height * minY,
            width: size.width * (maxX - minX),
            height: size.height * (maxY - minY)
        )
    }

    /// Gate opening on the front wall (scene coords).
    static func gatePoint(in size: CGSize) -> CGPoint {
        let r = rect(in: size)
        return CGPoint(x: r.midX, y: r.maxY)
    }

    /// Center-to-center spacing. Tight — poles must visually seal.
    /// Pole art is ~half transparent padding, so pitch stays small and draw width is ~2× pitch.
    static func polePitch(in size: CGSize) -> CGFloat {
        let yard = rect(in: size)
        guard yard.width > 8, yard.height > 8 else { return 8 }
        let ideal: CGFloat = 8.0
        let count = max(Int(round(yard.width / ideal)), 16)
        return max(yard.width / CGFloat(count), 6)
    }

    struct PoleSpot: Identifiable {
        let id: String
        let point: CGPoint
        let onBackWall: Bool
        let onFrontWall: Bool
        let isGatePost: Bool
        let isOpen: Bool
    }

    /// Dense single-pole ring. One empty cell at the front gate; sides stay on the front layer.
    static func poleSpots(in size: CGSize) -> [PoleSpot] {
        guard size.width > 32, size.height > 32 else { return [] }
        let r = rect(in: size)
        guard r.width > 8, r.height > 8 else { return [] }
        let pitch = polePitch(in: size)
        guard pitch > 0, pitch.isFinite else { return [] }
        var spots: [PoleSpot] = []

        let hCount = max(Int(round(r.width / pitch)), 18)
        // Single-cell gate — just wide enough for a small walker.
        let gate = max(2, min(hCount - 2, hCount / 2))
        for i in 0...hCount {
            let t = hCount == 0 ? 0 : CGFloat(i) / CGFloat(hCount)
            let x = r.minX + r.width * t
            spots.append(PoleSpot(id: "t\(i)", point: CGPoint(x: x, y: r.minY), onBackWall: true, onFrontWall: false, isGatePost: false, isOpen: false))
            if i == gate {
                spots.append(PoleSpot(id: "b\(i)", point: CGPoint(x: x, y: r.maxY), onBackWall: false, onFrontWall: true, isGatePost: false, isOpen: true))
            } else if i == gate - 1 || i == gate + 1 {
                spots.append(PoleSpot(id: "b\(i)", point: CGPoint(x: x, y: r.maxY), onBackWall: false, onFrontWall: true, isGatePost: true, isOpen: false))
            } else {
                spots.append(PoleSpot(id: "b\(i)", point: CGPoint(x: x, y: r.maxY), onBackWall: false, onFrontWall: true, isGatePost: false, isOpen: false))
            }
        }

        let vCount = max(Int(round(r.height / pitch)), 8)
        if vCount > 1 {
            for i in 1..<vCount {
                let t = CGFloat(i) / CGFloat(vCount)
                let y = r.minY + r.height * t
                spots.append(PoleSpot(id: "l\(i)", point: CGPoint(x: r.minX, y: y), onBackWall: false, onFrontWall: true, isGatePost: false, isOpen: false))
                spots.append(PoleSpot(id: "r\(i)", point: CGPoint(x: r.maxX, y: y), onBackWall: false, onFrontWall: true, isGatePost: false, isOpen: false))
            }
        }
        return spots
    }
}

/// Village floor from the painted dirt tile, feathered into the grass so it isn't a hard oval sticker.
private struct VillageDirtYard: View {
    var isNight = false

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                if UIImage(named: "camp_dirt") != nil {
                    Image("camp_dirt")
                        .resizable()
                        .scaledToFill()
                        .frame(width: size.width, height: size.height)
                        .clipped()
                        .opacity(isNight ? 0.55 : 0.92)
                } else {
                    RadialGradient(
                        colors: [
                            Color(red: 0.78, green: 0.64, blue: 0.44),
                            Color(red: 0.55, green: 0.42, blue: 0.28),
                        ],
                        center: .center,
                        startRadius: 8,
                        endRadius: min(size.width, size.height) * 0.55
                    )
                }
            }
            .mask(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [.white, .white, .white.opacity(0.85)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .padding(1)
            )
            .overlay {
                // Warm wash so vector grass + painted dirt share a color family.
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.85, green: 0.70, blue: 0.48).opacity(isNight ? 0.08 : 0.18),
                                Color(red: 0.40, green: 0.52, blue: 0.34).opacity(0.12),
                                .clear,
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: min(size.width, size.height) * 0.55
                        )
                    )
            }
        }
        .allowsHitTesting(false)
    }
}

/// Sky, sun/moon, hills, trees, weather, and slow clouds. Drawn behind every building.
private struct SceneBackdrop: View {
    var stage: CampStage = .camp
    var showBirds = true
    /// Clash-style framed base: stronger yard pad and less "infinite field" feel.
    var framedYard = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 12.0, paused: reduceMotion)) { context in
            let now = context.date
            let t = reduceMotion ? 0 : now.timeIntervalSinceReferenceDate
            let hour = Calendar.current.component(.hour, from: now)
            let isNight = hour < 6 || hour >= 20
            let isDusk = (hour >= 18 && hour < 20) || (hour >= 5 && hour < 7)
            GeometryReader { proxy in
                let w = proxy.size.width
                let h = proxy.size.height
                let grass = isNight
                    ? Color(red: 0.20, green: 0.30, blue: 0.22)
                    : Color(red: 0.45, green: 0.58, blue: 0.38)
                let grassDeep = isNight
                    ? Color(red: 0.14, green: 0.22, blue: 0.16)
                    : Color(red: 0.36, green: 0.48, blue: 0.30)

                ZStack {
                    LinearGradient(
                        colors: [grass, grassDeep],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    LinearGradient(
                        colors: skyColors(isNight: isNight, isDusk: isDusk),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: h * 0.13)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .mask(
                        LinearGradient(
                            colors: [.white, .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    if isNight {
                        Circle()
                            .fill(Color.white.opacity(0.85))
                            .frame(width: 20, height: 20)
                            .shadow(color: .white.opacity(0.35), radius: 8)
                            .position(x: w * 0.78, y: h * 0.05)
                        ForEach(0..<5, id: \.self) { i in
                            Circle()
                                .fill(Color.white.opacity(0.55))
                                .frame(width: 2, height: 2)
                                .position(
                                    x: w * (0.18 + Double(i) * 0.14),
                                    y: h * (0.03 + Double(i % 2) * 0.02)
                                )
                        }
                    } else {
                        Circle()
                            .fill(Color(red: 1.0, green: 0.92, blue: 0.66).opacity(isDusk ? 0.35 : 0.28))
                            .frame(width: 54, height: 54)
                            .position(x: w * 0.86, y: h * 0.045)
                        Circle()
                            .fill(isDusk ? Color(red: 1.0, green: 0.7, blue: 0.4) : Color(red: 1.0, green: 0.94, blue: 0.72))
                            .frame(width: 22, height: 22)
                            .position(x: w * 0.86, y: h * 0.045)
                    }

                    cloud(width: 44)
                        .position(x: wrapped(t * 4.0, span: w + 80) - 40, y: h * 0.035)
                    cloud(width: 30)
                        .position(x: wrapped(t * 2.5 + 140, span: w + 80) - 40, y: h * 0.06)

                    if !isNight, showBirds {
                        birdFlock(t: t, width: w, height: h)
                    }

                    if framedYard {
                        // Dirt fills the SAME rect the wall tiles ring — never a separate AI enclosure hole.
                        let yard = CampYardLayout.rect(in: CGSize(width: w, height: h))
                        VillageDirtYard(isNight: isNight)
                            .frame(width: yard.width, height: yard.height)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .position(x: yard.midX, y: yard.midY)

                        Capsule()
                            .fill(Color(red: 0.50, green: 0.38, blue: 0.24).opacity(isNight ? 0.28 : 0.38))
                            .frame(width: w * 0.52, height: 9)
                            .rotationEffect(.degrees(-8))
                            .position(x: w * 0.48, y: h * 0.58)
                        Capsule()
                            .fill(Color(red: 0.50, green: 0.38, blue: 0.24).opacity(isNight ? 0.22 : 0.30))
                            .frame(width: w * 0.40, height: 7)
                            .rotationEffect(.degrees(12))
                            .position(x: w * 0.55, y: h * 0.72)

                        ForEach(0..<10, id: \.self) { i in
                            Capsule()
                                .fill(Color(red: 0.36, green: 0.52, blue: 0.30).opacity(isNight ? 0.22 : 0.4))
                                .frame(width: 3, height: 6 + CGFloat(i % 3))
                                .rotationEffect(.degrees(Double(i) * 19))
                                .position(
                                    x: w * (0.22 + Double(i) * 0.06),
                                    y: h * (0.54 + Double((i * 3) % 5) * 0.035)
                                )
                        }
                    } else {
                        let yard = CampYardLayout.rect(in: CGSize(width: w, height: h))
                        VillageDirtYard(isNight: isNight)
                            .frame(width: yard.width * 0.92, height: yard.height * 0.92)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .opacity(0.85)
                            .position(x: yard.midX, y: yard.midY)
                    }

                    ForEach(0..<5, id: \.self) { i in
                        Capsule()
                            .fill(Color(red: 0.55, green: 0.52, blue: 0.48).opacity(isNight ? 0.35 : 0.55))
                            .frame(width: 5 + CGFloat(i % 2) * 3, height: 3)
                            .rotationEffect(.degrees(Double(i) * 28))
                            .position(
                                x: w * (0.28 + Double(i) * 0.11),
                                y: h * (0.72 + Double(i % 3) * 0.03)
                            )
                    }

                    if stage >= .outpost {
                        CampCrate()
                            .frame(width: 14, height: 12)
                            .position(x: w * 0.22, y: h * 0.74)
                        CampBarrel()
                            .frame(width: 10, height: 14)
                            .position(x: w * 0.78, y: h * 0.70)
                    }
                    if stage >= .village {
                        CampCrate()
                            .frame(width: 12, height: 10)
                            .position(x: w * 0.70, y: h * 0.78)
                    }

                    // Trees on the back ridge / yard edges — always on green, never in sky.
                    PalmTree(variant: 0)
                        .frame(width: framedYard ? 30 : 18, height: framedYard ? 50 : 30)
                        .position(x: framedYard ? 26 : 14, y: h * 0.42)
                    PalmTree(variant: 1)
                        .frame(width: framedYard ? 26 : 16, height: framedYard ? 44 : 26)
                        .position(x: w - (framedYard ? 26 : 14), y: h * 0.40)
                    PalmTree(variant: 0)
                        .frame(width: framedYard ? 24 : 14, height: framedYard ? 40 : 22)
                        .position(x: framedYard ? 56 : 28, y: h * 0.46)
                    PalmTree(variant: 1)
                        .frame(width: framedYard ? 28 : 15, height: framedYard ? 46 : 24)
                        .position(x: w - (framedYard ? 56 : 30), y: h * 0.44)
                    if framedYard {
                        PalmTree(variant: 0).frame(width: 32, height: 54).position(x: 20, y: h * 0.78)
                        PalmTree(variant: 1).frame(width: 28, height: 48).position(x: w - 20, y: h * 0.76)
                        PalmTree(variant: 0).frame(width: 22, height: 38).position(x: w * 0.10, y: h * 0.62)
                        PalmTree(variant: 1).frame(width: 24, height: 40).position(x: w * 0.90, y: h * 0.60)
                    }
                    if stage >= .outpost {
                        PalmTree(variant: 0)
                            .frame(width: framedYard ? 22 : 14, height: framedYard ? 36 : 22)
                            .position(x: framedYard ? 78 : 28, y: h * 0.48)
                    }
                    if stage >= .village {
                        PalmTree(variant: 1)
                            .frame(width: framedYard ? 24 : 15, height: framedYard ? 38 : 24)
                            .position(x: w - (framedYard ? 78 : 30), y: h * 0.46)
                    }
                }
            }
        }
    }

    private func skyColors(isNight: Bool, isDusk: Bool) -> [Color] {
        if isNight {
            return [Color(red: 0.12, green: 0.16, blue: 0.28), Color(red: 0.22, green: 0.24, blue: 0.34)]
        }
        if isDusk {
            return [Color(red: 0.92, green: 0.55, blue: 0.42), Color(red: 0.96, green: 0.82, blue: 0.62)]
        }
        return [Color(red: 0.62, green: 0.82, blue: 0.94), Color(red: 0.85, green: 0.92, blue: 0.88)]
    }

    private func cloud(width: CGFloat) -> some View {
        Capsule()
            .fill(Color.white.opacity(0.8))
            .frame(width: width, height: width * 0.32)
    }

    private func birdFlock(t: Double, width: CGFloat, height: CGFloat) -> some View {
        ForEach(0..<3, id: \.self) { i in
            let travel = wrapped(t * (9 + Double(i) * 2) + Double(i) * 70, span: width + 40)
            let arc = sin((travel / width) * .pi) * (10 + CGFloat(i) * 3)
            Path { path in
                path.move(to: .zero)
                path.addQuadCurve(to: CGPoint(x: 7, y: 0), control: CGPoint(x: 3.5, y: -3.5))
            }
            .stroke(Color(red: 0.25, green: 0.28, blue: 0.32).opacity(0.55), lineWidth: 1.2)
            .frame(width: 7, height: 4)
            .position(x: travel - 20, y: height * 0.055 + arc * 0.4 + CGFloat(i) * 4)
        }
    }

    private func wrapped(_ value: Double, span: CGFloat) -> CGFloat {
        let s = Double(span)
        guard s > 0 else { return 0 }
        var v = value.truncatingRemainder(dividingBy: s)
        if v < 0 { v += s }
        return CGFloat(v)
    }
}

/// Nearly flat ground meeting a thin sky — gentle roll, not a separate mountain.
private struct HorizonRidge: Shape {
    func path(in rect: CGRect) -> Path {
        func point(_ fx: CGFloat, _ fy: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + fx * rect.width, y: rect.minY + fy * rect.height)
        }
        var path = Path()
        // Horizon sits just under the sky band (~14–16%).
        path.move(to: point(0, 0.155))
        path.addQuadCurve(to: point(0.35, 0.135), control: point(0.18, 0.128))
        path.addQuadCurve(to: point(0.70, 0.145), control: point(0.52, 0.150))
        path.addQuadCurve(to: point(1, 0.150), control: point(0.88, 0.138))
        path.addLine(to: point(1, 1))
        path.addLine(to: point(0, 1))
        path.closeSubpath()
        return path
    }
}

/// Coastal palm for any leftover SwiftUI backdrop — never winter pines on the shore.
private struct PalmTree: View {
    var variant = 0

    var body: some View {
        let lean: CGFloat = variant.isMultiple(of: 2) ? 4 : -3
        ZStack(alignment: .bottom) {
            Ellipse()
                .fill(Color.black.opacity(0.22))
                .frame(width: 28, height: 6)
                .offset(y: 1)
            Canvas { ctx, size in
                let cx = size.width * 0.5
                var trunk = Path()
                trunk.move(to: CGPoint(x: cx - 2.5, y: size.height - 4))
                trunk.addQuadCurve(
                    to: CGPoint(x: cx + lean, y: size.height * 0.28),
                    control: CGPoint(x: cx - lean * 0.2, y: size.height * 0.55)
                )
                ctx.stroke(
                    trunk,
                    with: .color(Color(red: 0.62, green: 0.46, blue: 0.30)),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                let top = CGPoint(x: cx + lean, y: size.height * 0.28)
                for i in 0..<7 {
                    let a = -1.1 + CGFloat(i) * 0.35
                    var frond = Path()
                    frond.move(to: top)
                    frond.addQuadCurve(
                        to: CGPoint(x: top.x + cos(a) * 16, y: top.y + sin(a) * 10 + 8),
                        control: CGPoint(x: top.x + cos(a) * 7, y: top.y - 7)
                    )
                    ctx.stroke(
                        frond,
                        with: .color(Color(red: 0.28, green: 0.50, blue: 0.30)),
                        style: StrokeStyle(lineWidth: 2.4, lineCap: .round)
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

/// Forage points past the front gate only (shared by the scene ForEach).
private enum CampVillagers {
    static func forageSpots(in size: CGSize, gate: CGPoint) -> [CGPoint] {
        [
            CGPoint(x: gate.x - size.width * 0.06, y: gate.y + size.height * 0.08),
            CGPoint(x: gate.x + size.width * 0.06, y: gate.y + size.height * 0.09),
            CGPoint(x: gate.x - size.width * 0.10, y: gate.y + size.height * 0.11),
            CGPoint(x: gate.x + size.width * 0.10, y: gate.y + size.height * 0.10),
            CGPoint(x: gate.x - size.width * 0.03, y: gate.y + size.height * 0.13),
            CGPoint(x: gate.x + size.width * 0.03, y: gate.y + size.height * 0.12),
            CGPoint(x: gate.x - size.width * 0.08, y: gate.y + size.height * 0.07),
            CGPoint(x: gate.x + size.width * 0.08, y: gate.y + size.height * 0.08),
        ]
    }
}

/// ~10s out-and-back via the gate. Facing follows the current leg's horizontal direction only.
private struct TripGatherer: View {
    let index: Int
    let home: CGPoint
    let gate: CGPoint
    let forage: CGPoint
    let carryingWood: Bool
    let delivering: Bool
    let big: Bool
    let reduceMotion: Bool
    var onDeposit: ((Bool) -> Void)?

    private let tripSeconds: Double = 10

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: reduceMotion)) { context in
            let t = reduceMotion ? Double(index) : context.date.timeIntervalSinceReferenceDate
            let staggered = t + Double(index) * 2.6
            let tripIndex = Int(floor(staggered / tripSeconds))
            let u = staggered.truncatingRemainder(dividingBy: tripSeconds) / tripSeconds
            let sample = tripSample(u: u)
            let moving = sample.moving
            let step = (reduceMotion || !moving) ? 0 : staggered * 3.2

            StokeWalker(
                carryingWood: carryingWood,
                laden: sample.laden,
                step: step,
                faceLeft: sample.faceLeft
            )
            // Conservative: clearly smaller than shelter (~54–60pt art).
            .scaleEffect(big ? 0.95 : 0.85)
            .position(sample.pos)
            // Front wall is z=6. Inside yard stay under it; past the gate draw above it.
            .zIndex(sample.pos.y >= gate.y - 2 ? 7.5 : 2.4 + sample.pos.y * 0.01)
            .background {
                DepositWatcher(tripIndex: tripIndex, enabled: delivering) {
                    onDeposit?(carryingWood)
                }
            }
        }
    }

    private func tripSample(u: Double) -> (pos: CGPoint, faceLeft: Bool, laden: Bool, moving: Bool) {
        // Waypoints: Lodge door → gate → forage → gate → Lodge door
        let waypoints: [(CGPoint, CGPoint, ClosedRange<Double>, Bool)] = [
            (home, gate, 0.0...0.22, false),
            (gate, forage, 0.22...0.42, false),
            (forage, forage, 0.42...0.52, delivering),
            (forage, gate, 0.52...0.72, delivering),
            (gate, home, 0.72...1.0, delivering),
        ]

        for (a, b, range, laden) in waypoints {
            if u >= range.lowerBound && u <= range.upperBound {
                let span = range.upperBound - range.lowerBound
                let local = span > 0 ? (u - range.lowerBound) / span : 0
                let moving = a != b
                let pos = moving ? lerp(a, b, ease(local)) : a
                let faceLeft = face(from: a, to: b, fallbackLeft: forage.x < home.x)
                return (pos, faceLeft, laden, moving)
            }
        }
        return (home, forage.x < home.x, false, false)
    }

    private func face(from a: CGPoint, to b: CGPoint, fallbackLeft: Bool) -> Bool {
        let dx = b.x - a.x
        if abs(dx) < 4 { return fallbackLeft }
        return dx < 0
    }

    private func lerp(_ a: CGPoint, _ b: CGPoint, _ t: Double) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }

    private func ease(_ t: Double) -> Double {
        t * t * (3 - 2 * t)
    }
}

private struct DepositWatcher: View {
    let tripIndex: Int
    let enabled: Bool
    let onFire: () -> Void
    @State private var armed = false
    @State private var lastFired = -1

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .onAppear {
                lastFired = tripIndex
                armed = true
            }
            .onChange(of: tripIndex) { _, newValue in
                guard enabled, armed, newValue > lastFired else { return }
                lastFired = newValue
                onFire()
            }
    }
}

/// Hand-tuned vector gatherer — same ink as Lodge/Woodlot, controllable size.
private struct StokeWalker: View {
    var carryingWood = true
    var laden = true
    var step: Double = 0
    var faceLeft = true

    var body: some View {
        let stride = sin(step)
        let bob = abs(sin(step)) * 0.6
        let dir: CGFloat = faceLeft ? -1 : 1
        let skin = Color(red: 0.93, green: 0.76, blue: 0.58)
        let shirt = Color(red: 0.30, green: 0.50, blue: 0.48)
        let pants = Color(red: 0.40, green: 0.28, blue: 0.20)
        let hair = Color(red: 0.32, green: 0.20, blue: 0.14)
        let haul = carryingWood
            ? Color(red: 0.62, green: 0.42, blue: 0.26)
            : Color(red: 0.58, green: 0.58, blue: 0.55)

        ZStack(alignment: .bottom) {
            Ellipse()
                .fill(Color.black.opacity(0.16))
                .frame(width: 11, height: 3)
                .offset(y: 1)

            // Legs + boots
            Capsule()
                .fill(pants)
                .frame(width: 3.2, height: 7.5 + CGFloat(stride) * 1.4)
                .overlay(alignment: .bottom) {
                    Capsule().fill(hair).frame(width: 4, height: 2).offset(y: 0.5)
                }
                .offset(x: 2.2 * dir, y: -1)
            Capsule()
                .fill(pants.opacity(0.92))
                .frame(width: 3.2, height: 7.5 - CGFloat(stride) * 1.4)
                .overlay(alignment: .bottom) {
                    Capsule().fill(hair).frame(width: 4, height: 2).offset(y: 0.5)
                }
                .offset(x: -2.2 * dir, y: -1)

            // Torso with slight taper via overlay belt
            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                .fill(shirt)
                .frame(width: 9.5, height: 10)
                .overlay(alignment: .bottom) {
                    Capsule().fill(pants.opacity(0.85)).frame(width: 9.5, height: 2.5)
                }
                .offset(y: -9.5 - bob)

            // Far arm
            Capsule()
                .fill(skin)
                .frame(width: 2.6, height: 7)
                .rotationEffect(.degrees(Double(18 * dir)))
                .offset(x: -5.5 * dir, y: -11 - bob)

            // Near arm (holds haul)
            Capsule()
                .fill(skin)
                .frame(width: 2.6, height: laden ? 6 : 7)
                .rotationEffect(.degrees(Double(-12 * dir)))
                .offset(x: 5 * dir, y: -10.5 - bob)

            // Head
            ZStack {
                Circle()
                    .fill(skin)
                    .frame(width: 8.2, height: 8.2)
                // Hair cap
                Capsule()
                    .fill(hair)
                    .frame(width: 7.5, height: 3.2)
                    .offset(y: -2.8)
                // Nose
                Capsule()
                    .fill(skin.opacity(0.95))
                    .frame(width: 2.2, height: 2.4)
                    .offset(x: 2.6 * dir, y: 0.4)
                // Eye
                Circle()
                    .fill(Color(red: 0.18, green: 0.14, blue: 0.12))
                    .frame(width: 1.3, height: 1.3)
                    .offset(x: 1.6 * dir, y: -0.6)
            }
            .offset(y: -18.5 - bob)

            if laden {
                // Bundle in front of torso — never through body
                ZStack {
                    ForEach(0..<3, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 0.8, style: .continuous)
                            .fill(haul.opacity(1 - Double(i) * 0.08))
                            .frame(width: carryingWood ? 10 : 7, height: carryingWood ? 3.2 : 4)
                            .offset(y: CGFloat(i) * -2.2)
                    }
                }
                .offset(x: 5.5 * dir, y: -11 - bob)
            }
        }
        .frame(width: 24, height: 30)
        .accessibilityHidden(true)
    }
}

private struct CampCrate: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(Color(red: 0.55, green: 0.38, blue: 0.24))
                .frame(width: 14, height: 10)
            Path { path in
                path.move(to: CGPoint(x: 1, y: 5))
                path.addLine(to: CGPoint(x: 13, y: 5))
                path.move(to: CGPoint(x: 7, y: 1))
                path.addLine(to: CGPoint(x: 7, y: 9))
            }
            .stroke(Color(red: 0.35, green: 0.24, blue: 0.14).opacity(0.7), lineWidth: 1)
        }
    }
}

private struct CampBarrel: View {
    var body: some View {
        ZStack {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.48, green: 0.32, blue: 0.20), Color(red: 0.36, green: 0.24, blue: 0.14)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            VStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { _ in
                    Capsule()
                        .fill(Color(red: 0.55, green: 0.52, blue: 0.48).opacity(0.7))
                        .frame(height: 1.5)
                        .padding(.horizontal, 1)
                }
            }
        }
    }
}

/// Floating rebuild meter above a plot — wood/ember bar (not a green orb).
struct CoveRebuildBar: View {
    let title: String
    let progress: Double

    var body: some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.55), radius: 1, y: 1)
                .lineLimit(1)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.black.opacity(0.5))
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.72, blue: 0.32),
                                    Color(red: 0.90, green: 0.42, blue: 0.18),
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(10, geo.size.width * min(max(progress, 0), 1)))
                    Capsule()
                        .stroke(Color.white.opacity(0.45), lineWidth: 1)
                }
            }
            .frame(width: 78, height: 7)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color.black.opacity(0.42))
        )
        .accessibilityHidden(true)
    }
}

/// A small star and number on a building once it's been upgraded. Gold when it can't go any higher.
struct LevelBadge: View {
    let level: Int
    let isMax: Bool
    var compact = false

    var body: some View {
        HStack(spacing: 1) {
            Image(systemName: "star.fill")
                .font(.system(size: compact ? 6 : 8, weight: .bold))
            Text("\(level)")
                .font(.system(size: compact ? 8 : 10, weight: .heavy, design: .rounded))
        }
        .foregroundStyle(isMax ? Color(red: 0.36, green: 0.22, blue: 0.02) : .white)
        .padding(.horizontal, compact ? 3 : 5)
        .padding(.vertical, 2)
        .background(
            Capsule().fill(
                isMax
                    ? LinearGradient(colors: [Color(red: 1.0, green: 0.88, blue: 0.4), Color(red: 0.95, green: 0.72, blue: 0.2)], startPoint: .top, endPoint: .bottom)
                    : LinearGradient(colors: [Color(red: 0.86, green: 0.5, blue: 0.34), Color(red: 0.7, green: 0.36, blue: 0.24)], startPoint: .top, endPoint: .bottom)
            )
        )
        .overlay(Capsule().stroke(Color.white.opacity(0.9), lineWidth: 1))
        .shadow(color: .black.opacity(0.18), radius: 1.5, y: 1)
        .accessibilityHidden(true)
    }
}

/// Camp walls. Continuous solid palisade (not scattered sticks) with a front gate.
enum PalisadeSegment {
    case back, front, full
}

struct PalisadeView: View {
    let level: Int
    var compact = false
    var enclose = false
    var segment: PalisadeSegment = .full

    private var effectiveLevel: Int { max(level, 1) }

    private var postColor: Color {
        if level <= 0 { return Color(red: 0.55, green: 0.48, blue: 0.38).opacity(0.5) }
        switch level {
        case 1: return Color(red: 0.58, green: 0.40, blue: 0.26)
        case 2: return Color(red: 0.48, green: 0.32, blue: 0.20)
        case 3: return Color(red: 0.55, green: 0.52, blue: 0.48)
        case 4: return Color(red: 0.36, green: 0.38, blue: 0.42)
        default: return Color(red: 0.30, green: 0.32, blue: 0.36)
        }
    }

    private var tipColor: Color {
        if level <= 0 { return postColor }
        return level >= 5 ? Color(red: 0.92, green: 0.76, blue: 0.30) : postColor.opacity(0.95)
    }

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            if enclose {
                GroundedPalisade(
                    level: level,
                    effectiveLevel: effectiveLevel,
                    postColor: postColor,
                    tipColor: tipColor,
                    width: w,
                    height: h,
                    segment: segment
                )
            } else {
                frontFence(width: w, height: h)
            }
        }
        .accessibilityHidden(true)
    }

    private func frontFence(width w: CGFloat, height h: CGFloat) -> some View {
        let postCount = compact ? 8 : 12
        let postW: CGFloat = compact ? 4 : 5
        let fenceH: CGFloat = (compact ? 16 : 22) + CGFloat(effectiveLevel) * 2
        let span: CGFloat = compact ? 0.7 : 0.82
        let left = w * (1 - span) / 2
        let usable = w * span
        let gateStart = postCount / 2 - 1
        let gateEnd = gateStart + 1

        return ZStack(alignment: .bottom) {
            Capsule()
                .fill(Color.black.opacity(0.16))
                .frame(width: usable * 0.95, height: 6)
                .offset(y: -1)
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(postColor.opacity(level > 0 ? 0.9 : 0.4))
                .frame(width: usable * 0.9, height: fenceH * 0.45)
                .offset(y: -(fenceH * 0.2))
            ForEach(0..<postCount, id: \.self) { i in
                if i < gateStart || i > gateEnd {
                    let x = left + usable * CGFloat(i) / CGFloat(max(postCount - 1, 1))
                    VStack(spacing: 0) {
                        TriangleShape().fill(tipColor).frame(width: postW + 1, height: 5)
                        RoundedRectangle(cornerRadius: 1, style: .continuous)
                            .fill(postColor)
                            .frame(width: postW, height: fenceH - 5)
                    }
                    .position(x: x, y: h - fenceH / 2)
                }
            }
        }
        .frame(width: w, height: h, alignment: .bottom)
        .offset(y: compact ? -h * 0.04 : -2)
        .opacity(level > 0 ? 1 : 0.5)
    }
}

/// Clash-style single poles, packed tight. Level swaps same-size art (wood → stone).
private struct GroundedPalisade: View {
    let level: Int
    let effectiveLevel: Int
    let postColor: Color
    let tipColor: Color
    let width: CGFloat
    let height: CGFloat
    var segment: PalisadeSegment = .full

    private var size: CGSize { CGSize(width: width, height: height) }
    private var pitch: CGFloat { CampYardLayout.polePitch(in: size) }
    private var poleH: CGFloat { max(pitch * 3.1, 20) + CGFloat(max(effectiveLevel - 1, 0)) * 1.5 }

    private var poleAsset: String {
        let named: String
        switch max(level, 0) {
        case 0, 1: named = "camp_wall_pole"
        case 2: named = "camp_wall_pole_l2"
        case 3: named = "camp_wall_pole_l3"
        case 4: named = "camp_wall_pole_l4"
        default: named = "camp_wall_pole_l5"
        }
        if UIImage(named: named) != nil { return named }
        if UIImage(named: "camp_wall_pole") != nil { return "camp_wall_pole" }
        return "camp_wall"
    }

    var body: some View {
        let safePitch = max(pitch, 5.5)
        let safePoleH = max(poleH, 20)
        let yard = CampYardLayout.rect(in: size)
        let visible = CampYardLayout.poleSpots(in: size).filter { spot in
            guard !spot.isOpen else { return false }
            switch segment {
            case .back: return spot.onBackWall
            case .front: return spot.onFrontWall
            case .full: return true
            }
        }

        ZStack {
            if segment == .front || segment == .full, size.width > 32 {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .stroke(Color(red: 0.40, green: 0.28, blue: 0.16).opacity(level > 0 ? 0.5 : 0.18), lineWidth: 6)
                    .frame(width: yard.width + safePitch * 0.6, height: yard.height + 3)
                    .position(x: yard.midX, y: yard.midY + 2)
            }

            ForEach(visible) { spot in
                poleSprite(isGate: spot.isGatePost, pitch: safePitch, height: safePoleH)
                    .position(x: spot.point.x, y: spot.point.y - safePoleH * 0.40)
            }

            // Narrow gate lintel over the single open cell
            if level > 0, segment == .front || segment == .full, size.width > 32 {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.80, green: 0.46, blue: 0.28), Color(red: 0.58, green: 0.30, blue: 0.18)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: safePitch * 1.6, height: 3.5)
                    .position(x: yard.midX, y: yard.maxY - safePoleH - 1)
            }
        }
        .frame(width: max(width, 1), height: max(height, 1))
        .opacity(level > 0 ? 1 : 0.40)
        .allowsHitTesting(false)
    }

    private func poleSprite(isGate: Bool, pitch: CGFloat, height h: CGFloat) -> some View {
        // Vector poles share the camp ink — controllable width so stems seal reliably.
        let stemW = pitch * (isGate ? 1.05 : 1.12)
        let drawH = h * (isGate ? 1.08 : 1.0)
        let band = level >= 3
            ? Color(red: 0.62, green: 0.62, blue: 0.60)
            : Color(red: 0.72, green: 0.58, blue: 0.38)
        return ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                TriangleShape()
                    .fill(tipColor)
                    .frame(width: stemW * 0.95, height: 6)
                RoundedRectangle(cornerRadius: stemW * 0.35, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                postColor.opacity(0.92),
                                postColor,
                                postColor.opacity(0.85),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: stemW, height: drawH - 6)
                    .overlay(alignment: .top) {
                        Capsule().fill(band.opacity(0.85)).frame(width: stemW * 1.05, height: 2.2).offset(y: 5)
                    }
                    .overlay(alignment: .bottom) {
                        Capsule().fill(band.opacity(0.75)).frame(width: stemW * 1.05, height: 2.2).offset(y: -6)
                    }
            }
        }
        .frame(width: stemW * 1.15, height: drawH)
        .shadow(color: .black.opacity(0.16), radius: 0.6, y: 0.4)
    }
}

/// Painted banner by the Hearth.
struct BannerView: View {
    let level: Int

    private var flagColor: Color {
        switch level {
        case 1: return Color(red: 0.78, green: 0.42, blue: 0.28)
        case 2: return Color(red: 0.80, green: 0.25, blue: 0.22)
        default: return Color(red: 0.95, green: 0.72, blue: 0.2)
        }
    }

    var body: some View {
        Group {
            if UIImage(named: "camp_banner") != nil {
                Image("camp_banner")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 34 + CGFloat(level) * 3, height: 48 + CGFloat(level) * 3)
            } else {
                ZStack(alignment: .topLeading) {
                    Rectangle()
                        .fill(Color(red: 0.36, green: 0.24, blue: 0.16))
                        .frame(width: 2.5, height: 38)
                    PennantShape(forks: level >= 2)
                        .fill(flagColor)
                        .frame(width: 20 + CGFloat(level) * 3, height: 14)
                        .offset(x: 2.5, y: 1)
                }
                .frame(width: 34, height: 38, alignment: .topLeading)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct PennantShape: Shape {
    let forks: Bool
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        if forks {
            p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.2, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        } else {
            p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.1, y: rect.maxY))
        }
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
