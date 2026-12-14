import SwiftUI
import UIKit

/// Illustrated characters. Each one is a set of full-length images named `<prefix>_<expression>`,
/// all framed the same way: head near the top, feet near the bottom.
enum CharacterArt {
    /// Where the figure sits inside every image, as fractions of the image size.
    static let figureTop = 0.035
    static let figureBottom = 0.96
    static let headCenter = CGPoint(x: 0.475, y: 0.11)
    static let aspect = 720.0 / 1280.0

    private static var known: [String: Bool] = [:]

    /// The image to show for this character and expression, or nil when it has no art.
    static func image(for spec: CharacterSpec, expression: Expression) -> String? {
        guard let prefix = spec.art else { return nil }
        for name in candidates(expression) {
            let asset = "\(prefix)_\(name)"
            if exists(asset) { return asset }
        }
        return nil
    }

    /// The art has no separate wave or cheer images. The laugh picture already has a raised hand,
    /// so a wave or cheer pose shows that instead of the plain expression.
    static func artExpression(for pose: Pose, expression: Expression) -> Expression {
        let openHanded: Set<Expression> = [.neutral, .happy, .laugh]
        if (pose == .wave || pose == .cheer) && openHanded.contains(expression) { return .laugh }
        return expression
    }

    /// Not every character has every expression, so each one falls back to the closest feeling.
    private static func candidates(_ expression: Expression) -> [String] {
        switch expression {
        case .neutral: return ["neutral", "happy"]
        case .happy: return ["happy", "neutral"]
        case .laugh: return ["laugh", "cheer", "happy"]
        case .surprised: return ["surprised", "happy", "neutral"]
        case .sad: return ["sad", "thinking", "neutral"]
        case .nervous: return ["thinking", "sad", "neutral"]
        case .thinking: return ["thinking", "neutral"]
        case .flirty: return ["happy", "neutral"]
        case .angry: return ["sad", "thinking", "neutral"]
        }
    }

    private static func exists(_ asset: String) -> Bool {
        if let hit = known[asset] { return hit }
        let hit = UIImage(named: asset) != nil
        known[asset] = hit
        return hit
    }
}

/// The starting looks the player picks from.
enum ArtLook: String, CaseIterable, Identifiable {
    case a, b, c, d

    var id: String { rawValue }
    var prefix: String { "art_look_\(rawValue)" }

    var gender: PlayerGender {
        switch self {
        case .a, .c: return .boy
        case .b, .d: return .girl
        }
    }

    init?(prefix: String?) {
        guard let prefix, let look = ArtLook.allCases.first(where: { $0.prefix == prefix }) else { return nil }
        self = look
    }

    /// The closest look to a drawn character, so older players keep roughly who they were.
    static func closest(to spec: CharacterSpec, gender: PlayerGender) -> ArtLook {
        let deep = (CharacterPalette.skins.firstIndex(of: spec.skin) ?? 1) >= 4
        switch gender {
        case .boy: return deep ? .c : .a
        case .girl: return deep ? .d : .b
        }
    }
}

/// A full-length illustrated figure. Feet sit on the bottom edge and the height fills the frame.
/// Wider than the rig, so it may spill past the frame's sides.
struct ArtFigure: View {
    let image: String
    var pose: Pose = .stand
    var flipped = false
    var alive = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Each figure breathes on its own clock, so two people on screen never move in lockstep.
    private var phase: Double {
        Double(image.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) % 997 }) / 97
    }

    @ViewBuilder private var rendered: some View {
        GeometryReader { geo in
            let figure = CharacterArt.figureBottom - CharacterArt.figureTop
            let h = geo.size.height / figure
            let w = h * CharacterArt.aspect
            TimelineView(.animation(minimumInterval: 1 / 30, paused: !alive || reduceMotion)) { timeline in
                let idle = Idle(time: timeline.date.timeIntervalSinceReferenceDate + phase, on: alive && !reduceMotion)
                Image(image)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: w, height: h)
                    .id(image)
                    .transition(.opacity)
                    .scaleEffect(x: (flipped ? -1 : 1) * idle.scaleX, y: idle.scaleY, anchor: .bottom)
                    .rotationEffect(.degrees(pose.lean * 0.6 + idle.sway), anchor: .bottom)
                    .offset(x: idle.shift * w, y: -pose.lift * geo.size.height / 420)
                    .position(x: geo.size.width / 2, y: geo.size.height + (1 - CharacterArt.figureBottom) * h - h / 2)
                    .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
                    .animation(.easeInOut(duration: 0.22), value: image)
                    .animation(.spring(response: 0.5, dampingFraction: 0.75), value: pose)
            }
        }
    }

    /// Standing still, people breathe, sway a little and now and then shift their weight.
    private struct Idle {
        var scaleX: CGFloat = 1
        var scaleY: CGFloat = 1
        var sway: Double = 0
        var shift: CGFloat = 0

        init(time t: Double, on: Bool) {
            guard on else { return }
            let breath = sin(t * 2 * .pi / 3.4)
            scaleY = 1 + 0.011 * breath
            scaleX = 1 - 0.004 * breath
            sway = 0.6 * sin(t * 2 * .pi / 6.8) + 0.25 * sin(t * 2 * .pi / 11.3)
            // Mostly still, with a slow lean onto the other foot every so often.
            let weight = sin(t * 2 * .pi / 17)
            shift = 0.006 * weight * weight * weight
        }
    }

    var body: some View {
        rendered.accessibilityHidden(true)
    }
}

/// Head and shoulders cropped from an illustrated figure.
struct ArtBust: View {
    let image: String

    @ViewBuilder private var rendered: some View {
        GeometryReader { geo in
            let side = geo.size.width
            let h = side * 4.4
            let w = h * CharacterArt.aspect
            let head = CharacterArt.headCenter
            Image(image)
                .resizable()
                .interpolation(.high)
                .frame(width: w, height: h)
                .position(
                    x: side / 2 + (0.5 - head.x) * w,
                    y: side * 0.5 + (0.5 - head.y) * h
                )
        }
        .aspectRatio(1, contentMode: .fit)
        .clipped()
    }

    var body: some View {
        rendered.accessibilityHidden(true)
    }
}
