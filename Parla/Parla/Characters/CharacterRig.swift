import SwiftUI

// MARK: - Colors

/// A color stored as a hex number so a character can be saved as plain JSON.
struct RGB: Codable, Equatable, Hashable {
    var hex: UInt32

    init(_ hex: UInt32) { self.hex = hex }

    init(from decoder: Decoder) throws {
        hex = try decoder.singleValueContainer().decode(UInt32.self)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(hex)
    }

    private var r: Double { Double((hex >> 16) & 0xFF) / 255 }
    private var g: Double { Double((hex >> 8) & 0xFF) / 255 }
    private var b: Double { Double(hex & 0xFF) / 255 }

    var color: Color { Color(red: r, green: g, blue: b) }

    /// Negative darkens, positive lightens.
    func shaded(_ amount: Double) -> Color {
        func mix(_ v: Double) -> Double {
            amount >= 0 ? v + (1 - v) * amount : v * (1 + amount)
        }
        return Color(red: mix(r), green: mix(g), blue: mix(b))
    }
}

// MARK: - Look

enum HairStyle: String, Codable, CaseIterable, Identifiable {
    case short, buzz, curly, bob, long, bun
    var id: String { rawValue }
    var label: String {
        switch self {
        case .short: return "Short"
        case .buzz: return "Buzz"
        case .curly: return "Curly"
        case .bob: return "Bob"
        case .long: return "Long"
        case .bun: return "Bun"
        }
    }
}

enum OutfitStyle: String, Codable, CaseIterable, Identifiable {
    case tee, hoodie, jacket
    var id: String { rawValue }
    var label: String {
        switch self {
        case .tee: return "Tee"
        case .hoodie: return "Hoodie"
        case .jacket: return "Jacket"
        }
    }
}

enum BodyBuild: String, Codable, CaseIterable, Identifiable {
    case slim, average, broad
    var id: String { rawValue }
    var label: String {
        switch self {
        case .slim: return "Slim"
        case .average: return "Average"
        case .broad: return "Fuller"
        }
    }
    var shoulder: CGFloat {
        switch self { case .slim: return 74; case .average: return 82; case .broad: return 94 }
    }
    var waist: CGFloat {
        switch self { case .slim: return 62; case .average: return 72; case .broad: return 90 }
    }
    var arm: CGFloat {
        switch self { case .slim: return 17; case .average: return 19; case .broad: return 23 }
    }
    var leg: CGFloat {
        switch self { case .slim: return 28; case .average: return 31; case .broad: return 37 }
    }
}

/// Everything that makes one character look like themselves. Saved as JSON.
struct CharacterSpec: Codable, Equatable {
    var skin: RGB = CharacterPalette.skins[1]
    var hair: RGB = CharacterPalette.hairs[1]
    var eyes: RGB = RGB(0x4A2F1E)
    var top: RGB = CharacterPalette.tops[0]
    var bottom: RGB = CharacterPalette.bottoms[0]
    var shoes: RGB = RGB(0xF3EDE4)
    var hairStyle: HairStyle = .short
    var outfit: OutfitStyle = .tee
    var build: BodyBuild = .average
    var glasses = false
    var freckles = false
    var lashes = false
    /// Asset prefix for an illustrated version of this character. Drawn with the rig when nil or missing.
    var art: String?

    init() {}

    enum CodingKeys: String, CodingKey {
        case skin, hair, eyes, top, bottom, shoes, hairStyle, outfit, build, glasses, freckles, lashes, art
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = CharacterSpec()
        skin = try c.decodeIfPresent(RGB.self, forKey: .skin) ?? d.skin
        hair = try c.decodeIfPresent(RGB.self, forKey: .hair) ?? d.hair
        eyes = try c.decodeIfPresent(RGB.self, forKey: .eyes) ?? d.eyes
        top = try c.decodeIfPresent(RGB.self, forKey: .top) ?? d.top
        bottom = try c.decodeIfPresent(RGB.self, forKey: .bottom) ?? d.bottom
        shoes = try c.decodeIfPresent(RGB.self, forKey: .shoes) ?? d.shoes
        hairStyle = try c.decodeIfPresent(HairStyle.self, forKey: .hairStyle) ?? d.hairStyle
        outfit = try c.decodeIfPresent(OutfitStyle.self, forKey: .outfit) ?? d.outfit
        build = try c.decodeIfPresent(BodyBuild.self, forKey: .build) ?? d.build
        glasses = try c.decodeIfPresent(Bool.self, forKey: .glasses) ?? false
        freckles = try c.decodeIfPresent(Bool.self, forKey: .freckles) ?? false
        lashes = try c.decodeIfPresent(Bool.self, forKey: .lashes) ?? false
        art = try c.decodeIfPresent(String.self, forKey: .art)
    }
}

enum CharacterPalette {
    static let skins: [RGB] = [0xF7DCC8, 0xF0C8A4, 0xE3AB82, 0xCC8C5E, 0xAD6E45, 0x8A5230, 0x6A3B24, 0x4E2A1B].map(RGB.init)
    static let hairs: [RGB] = [0x1F1A1D, 0x3A2418, 0x6B4429, 0x9A5B30, 0xC99A4A, 0xE8D08A, 0xB5472A, 0x8C8C94, 0x2E8C94, 0xE27FA3].map(RGB.init)
    static let tops: [RGB] = [0x2E8C94, 0xEB736B, 0xF2B84B, 0x5B7BD5, 0x7FB77E, 0x9C6BC4, 0xF3EDE4, 0x38343C, 0xC95F7A, 0x8A6A4F].map(RGB.init)
    static let eyes: [RGB] = [0x4A2F1E, 0x2F7A58, 0x3C6FA8, 0x8A6A2E, 0x24222A, 0x7B7F86].map(RGB.init)
    static let bottoms: [RGB] = [0x3E5C7A, 0x38343C, 0x8A6A4F, 0xBFA98A, 0x5B4A6B, 0x2F5D4E].map(RGB.init)
}

// MARK: - Expressions

struct FaceParams: Equatable {
    var eyeOpen: Double = 1
    var happyEyes: Double = 0
    /// Positive lifts the inner ends (worried), negative lowers them (angry).
    var browTilt: Double = 0
    var browRaise: Double = 0
    var browRaiseRight: Double = 0
    var smile: Double = 0.35
    var mouthOpen: Double = 0
    var mouthWidth: Double = 1
    var lookX: Double = 0
    var lookY: Double = 0
    var blush: Double = 0
    var sweat: Double = 0
}

enum Expression: String, Codable, CaseIterable, Identifiable {
    case neutral, happy, laugh, surprised, sad, nervous, thinking, flirty, angry

    var id: String { rawValue }

    var face: FaceParams {
        var f = FaceParams()
        switch self {
        case .neutral:
            break
        case .happy:
            f.smile = 0.85; f.browRaise = 2; f.blush = 0.25
        case .laugh:
            f.eyeOpen = 0; f.happyEyes = 1; f.smile = 1; f.mouthOpen = 0.9; f.browRaise = 3; f.blush = 0.3
        case .surprised:
            f.eyeOpen = 1.2; f.browRaise = 6; f.smile = 0; f.mouthOpen = 0.85; f.mouthWidth = 0.45
        case .sad:
            f.browTilt = 14; f.smile = -0.8; f.eyeOpen = 0.9; f.lookY = 0.5
        case .nervous:
            f.browTilt = 9; f.smile = -0.1; f.mouthOpen = 0.18; f.mouthWidth = 0.8; f.lookX = 0.6; f.sweat = 1
        case .thinking:
            f.browRaiseRight = 5; f.smile = 0; f.mouthWidth = 0.6; f.lookX = 0.7; f.lookY = -0.6
        case .flirty:
            f.eyeOpen = 0.55; f.smile = 0.6; f.browRaiseRight = 3; f.blush = 0.6
        case .angry:
            f.browTilt = -16; f.smile = -0.5; f.eyeOpen = 0.8
        }
        return f
    }
}

// MARK: - Poses

/// Joint angles in degrees. Shoulders: 0 hangs down, 90 is straight out, 180 is overhead.
/// Elbows: positive folds the forearm toward the torso, negative folds it up and away.
struct Pose: Equatable {
    var lShoulder: Double = 6
    var lElbow: Double = 4
    var rShoulder: Double = 6
    var rElbow: Double = 4
    var lLeg: Double = 3
    var rLeg: Double = 3
    var lean: Double = 0
    var headTilt: Double = 0
    var lift: Double = 0

    static let stand = Pose()
    static let wave = Pose(rShoulder: 118, rElbow: -62, headTilt: -3)
    static let talk = Pose(lShoulder: 8, lElbow: 6, rShoulder: 42, rElbow: -78)
    static let point = Pose(rShoulder: 92, rElbow: -6, lean: -2)
    static let think = Pose(lShoulder: 8, lElbow: 4, rShoulder: 40, rElbow: -175, headTilt: 5)
    static let shrug = Pose(lShoulder: 18, lElbow: -80, rShoulder: 18, rElbow: -80, headTilt: 4)
    static let hips = Pose(lShoulder: 42, lElbow: 85, rShoulder: 42, rElbow: 85)
    static let heart = Pose(lShoulder: 8, lElbow: 4, rShoulder: 14, rElbow: 150, headTilt: 3)
    static let cheer = Pose(lShoulder: 150, lElbow: -12, rShoulder: 150, rElbow: -12, lift: 8)
    static let carry = Pose(lShoulder: 8, lElbow: 4, rShoulder: 14, rElbow: 6, lean: 2)
    static let phone = Pose(lShoulder: 8, lElbow: 4, rShoulder: 48, rElbow: -170, headTilt: -3)
    static let walk = Pose(lShoulder: 22, lElbow: -10, rShoulder: -14, rElbow: 14, lLeg: 11, rLeg: -9)
    static let sip = Pose(lShoulder: 8, lElbow: 4, rShoulder: 22, rElbow: 128)
    static let shy = Pose(lShoulder: 14, lElbow: 50, rShoulder: 14, rElbow: 50, lean: -3, headTilt: 6)

    static let all: [(name: String, pose: Pose)] = [
        ("Stand", .stand), ("Wave", .wave), ("Talk", .talk), ("Point", .point),
        ("Think", .think), ("Shrug", .shrug), ("Hips", .hips), ("Heart", .heart),
        ("Cheer", .cheer), ("Carry", .carry), ("Phone", .phone), ("Walk", .walk), ("Shy", .shy), ("Sip", .sip)
    ]
}

enum Prop: String, Codable {
    case none, suitcase, phone, cup
}

// MARK: - Shapes

private let ink = Color(red: 0.16, green: 0.11, blue: 0.13)

private struct TorsoShape: Shape {
    var shoulder: CGFloat
    var waist: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let cx = rect.midX
        let s = shoulder / 2
        let w = waist / 2
        let h = rect.height
        p.move(to: CGPoint(x: cx - s + 18, y: 0))
        p.addQuadCurve(to: CGPoint(x: cx - s, y: 26), control: CGPoint(x: cx - s - 1, y: 0))
        p.addCurve(to: CGPoint(x: cx - w, y: h * 0.8), control1: CGPoint(x: cx - s - 2, y: h * 0.42), control2: CGPoint(x: cx - w - 3, y: h * 0.58))
        p.addQuadCurve(to: CGPoint(x: cx - w + 14, y: h), control: CGPoint(x: cx - w, y: h))
        p.addLine(to: CGPoint(x: cx + w - 14, y: h))
        p.addQuadCurve(to: CGPoint(x: cx + w, y: h * 0.8), control: CGPoint(x: cx + w, y: h))
        p.addCurve(to: CGPoint(x: cx + s, y: 26), control1: CGPoint(x: cx + w + 3, y: h * 0.58), control2: CGPoint(x: cx + s + 2, y: h * 0.42))
        p.addQuadCurve(to: CGPoint(x: cx + s - 18, y: 0), control: CGPoint(x: cx + s + 1, y: 0))
        p.closeSubpath()
        return p
    }
}

/// Long and bob hair as one continuous piece: the dome, the fringe, and both sides drawn as a single outline.
/// Separate side pieces left visible seams against the cap, which read as a helmet with two extra strips.
private struct HairBand: Shape {
    var fringe: HairCap.Fringe
    /// How far the sides hang below the cap, in head units.
    var drop: CGFloat

    func path(in rect: CGRect) -> Path {
        let d = drop
        var p = Path()
        p.move(to: CGPoint(x: 8, y: 58))
        p.addCurve(to: CGPoint(x: 50, y: -6), control1: CGPoint(x: -3, y: 14), control2: CGPoint(x: 22, y: -8))
        p.addCurve(to: CGPoint(x: 92, y: 58), control1: CGPoint(x: 78, y: -8), control2: CGPoint(x: 103, y: 14))
        // outside of the right side, down to the hem
        p.addCurve(to: CGPoint(x: 96, y: d), control1: CGPoint(x: 96, y: 74), control2: CGPoint(x: 98, y: d - 20))
        p.addQuadCurve(to: CGPoint(x: 86, y: d), control: CGPoint(x: 92, y: d + 4))
        // inside of the right side, back up to the fringe
        let rightInner: CGPoint
        switch fringe {
        case .parted: rightInner = CGPoint(x: 87, y: 42)
        case .locks: rightInner = CGPoint(x: 88, y: 18)
        default: rightInner = CGPoint(x: 88, y: 40)
        }
        p.addCurve(to: rightInner, control1: CGPoint(x: 88, y: d - 14), control2: CGPoint(x: rightInner.x + 1, y: rightInner.y + 14))
        switch fringe {
        case .parted:
            p.addQuadCurve(to: CGPoint(x: 48, y: 26), control: CGPoint(x: 74, y: 40))
            p.addQuadCurve(to: CGPoint(x: 13, y: 42), control: CGPoint(x: 28, y: 40))
        case .locks:
            // the hairline sits high; the locks below cover the forehead
            p.addQuadCurve(to: CGPoint(x: 50, y: 12), control: CGPoint(x: 76, y: 10))
            p.addQuadCurve(to: CGPoint(x: 12, y: 18), control: CGPoint(x: 26, y: 10))
        default:
            p.addQuadCurve(to: CGPoint(x: 50, y: 30), control: CGPoint(x: 76, y: 38))
            p.addQuadCurve(to: CGPoint(x: 22, y: 38), control: CGPoint(x: 34, y: 22))
            p.addQuadCurve(to: CGPoint(x: 12, y: 46), control: CGPoint(x: 16, y: 38))
        }
        // inside of the left side, down to the hem, then the outside back up to the crown
        let leftInner: CGPoint
        switch fringe {
        case .parted: leftInner = CGPoint(x: 13, y: 42)
        case .locks: leftInner = CGPoint(x: 12, y: 18)
        default: leftInner = CGPoint(x: 12, y: 46)
        }
        p.addCurve(to: CGPoint(x: 14, y: d), control1: CGPoint(x: leftInner.x - 1, y: leftInner.y + 14), control2: CGPoint(x: 12, y: d - 14))
        p.addQuadCurve(to: CGPoint(x: 4, y: d), control: CGPoint(x: 10, y: d + 4))
        p.addCurve(to: CGPoint(x: 8, y: 58), control1: CGPoint(x: 0, y: d - 20), control2: CGPoint(x: 2, y: 74))
        p.closeSubpath()
        return p
    }
}

private struct HairCap: Shape {
    enum Fringe { case swept, straight, high, parted, locks }
    var fringe: Fringe

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 8, y: 58))
        p.addCurve(to: CGPoint(x: 50, y: -6), control1: CGPoint(x: -3, y: 14), control2: CGPoint(x: 22, y: -8))
        p.addCurve(to: CGPoint(x: 92, y: 58), control1: CGPoint(x: 78, y: -8), control2: CGPoint(x: 103, y: 14))
        switch fringe {
        case .swept:
            p.addLine(to: CGPoint(x: 88, y: 40))
            p.addQuadCurve(to: CGPoint(x: 50, y: 30), control: CGPoint(x: 76, y: 38))
            p.addQuadCurve(to: CGPoint(x: 22, y: 38), control: CGPoint(x: 34, y: 22))
            p.addQuadCurve(to: CGPoint(x: 12, y: 46), control: CGPoint(x: 16, y: 38))
        case .straight:
            p.addLine(to: CGPoint(x: 88, y: 36))
            p.addQuadCurve(to: CGPoint(x: 12, y: 36), control: CGPoint(x: 50, y: 44))
        case .high:
            p.addLine(to: CGPoint(x: 88, y: 34))
            p.addQuadCurve(to: CGPoint(x: 12, y: 34), control: CGPoint(x: 50, y: 18))
        case .parted:
            p.addLine(to: CGPoint(x: 87, y: 42))
            p.addQuadCurve(to: CGPoint(x: 48, y: 26), control: CGPoint(x: 74, y: 40))
            p.addQuadCurve(to: CGPoint(x: 13, y: 42), control: CGPoint(x: 28, y: 40))
        case .locks:
            p.addLine(to: CGPoint(x: 88, y: 18))
            p.addQuadCurve(to: CGPoint(x: 12, y: 18), control: CGPoint(x: 50, y: 6))
        }
        p.closeSubpath()
        return p
    }
}

/// One tapered lock of fringe. Its tip leans to the side it falls toward.
/// Where the hairline sits at this x. Locks start just inside it, so no skin shows above them.
private func hairlineY(_ x: CGFloat) -> CGFloat {
    12 + 6 * pow((x - 50) / 38, 2) - 2.5
}

/// The outline of the head's hair. Locks are clipped to it so they never poke past the crown.
private struct HeadSilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 8, y: 58))
        p.addCurve(to: CGPoint(x: 50, y: -6), control1: CGPoint(x: -3, y: 14), control2: CGPoint(x: 22, y: -8))
        p.addCurve(to: CGPoint(x: 92, y: 58), control1: CGPoint(x: 78, y: -8), control2: CGPoint(x: 103, y: 14))
        p.addLine(to: CGPoint(x: 92, y: 130))
        p.addLine(to: CGPoint(x: 8, y: 130))
        p.closeSubpath()
        return p
    }
}

private struct HairLock: Shape {
    let x: CGFloat
    let tipY: CGFloat
    let lean: CGFloat
    let width: CGFloat

    func path(in rect: CGRect) -> Path {
        let top = hairlineY(x)
        let tip = CGPoint(x: x + lean, y: tipY)
        var p = Path()
        p.move(to: CGPoint(x: x - width, y: top))
        p.addQuadCurve(to: tip, control: CGPoint(x: x - width * 1.15, y: top + (tipY - top) * 0.72))
        p.addQuadCurve(to: CGPoint(x: x + width, y: top), control: CGPoint(x: x + width * 0.95 + lean * 0.4, y: top + (tipY - top) * 0.7))
        p.closeSubpath()
        return p
    }
}

/// The soft strand line down the middle of a lock.
private struct HairStrand: Shape {
    let x: CGFloat
    let tipY: CGFloat
    let lean: CGFloat

    func path(in rect: CGRect) -> Path {
        let top = hairlineY(x) + 3
        var p = Path()
        p.move(to: CGPoint(x: x + lean * 0.2, y: top))
        p.addQuadCurve(to: CGPoint(x: x + lean, y: tipY - 3), control: CGPoint(x: x, y: top + (tipY - top) * 0.6))
        return p
    }
}

/// A few curved glints that follow the crown, instead of one straight dash.
private struct HairGlints: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 26, y: 12))
        p.addQuadCurve(to: CGPoint(x: 42, y: 5), control: CGPoint(x: 28, y: 4))
        p.move(to: CGPoint(x: 52, y: 4))
        p.addQuadCurve(to: CGPoint(x: 66, y: 7), control: CGPoint(x: 62, y: 1))
        return p
    }
}

/// The fringe as separate locks with small gaps, so it reads as hair rather than a cap.
private struct FringeLocks: View {
    let hair: RGB

    private let locks: [(x: CGFloat, tipY: CGFloat, lean: CGFloat, width: CGFloat)] = [
        (15, 38, -6, 6.5), (25, 46, -4, 6.5), (35, 40, -3, 6.5), (45, 47, -1, 6.5),
        (55, 39, 1, 6.5), (65, 45, 3, 6.5), (75, 37, 5, 6.5), (86, 43, 7, 6)
    ]

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(locks.enumerated()), id: \.offset) { i, lock in
                let tone = [hair.shaded(0.1), hair.color, hair.shaded(-0.1)][i % 3]
                HairLock(x: lock.x, tipY: lock.tipY, lean: lock.lean, width: lock.width)
                    .fill(tone)
                HairLock(x: lock.x, tipY: lock.tipY, lean: lock.lean, width: lock.width)
                    .stroke(hair.shaded(-0.3).opacity(0.5), lineWidth: 0.7)
                HairStrand(x: lock.x, tipY: lock.tipY, lean: lock.lean)
                    .stroke(hair.shaded(-0.3).opacity(0.35), style: StrokeStyle(lineWidth: 0.8, lineCap: .round))
            }
        }
        .frame(width: 100, height: 120, alignment: .topLeading)
        .clipShape(HeadSilhouette())
    }
}

struct MouthShape: Shape {
    var smile: Double
    var open: Double

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(smile, open) }
        set { smile = newValue.first; open = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let cornerY = h * (0.45 - 0.30 * smile)
        let left = CGPoint(x: 0, y: cornerY)
        let right = CGPoint(x: w, y: cornerY)
        let upper = CGPoint(x: w / 2, y: cornerY + h * 0.55 * smile)
        let lower = CGPoint(x: w / 2, y: cornerY + h * (0.55 * smile + 1.15 * open) + h * 0.06)
        var p = Path()
        p.move(to: left)
        p.addQuadCurve(to: right, control: upper)
        p.addQuadCurve(to: left, control: lower)
        p.closeSubpath()
        return p
    }
}

private struct HappyArc: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.midX, y: -rect.height * 0.5))
        return p
    }
}

private struct BrowArc: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.midX, y: -rect.height * 0.7))
        return p
    }
}

// MARK: - Head

private struct EyeView: View {
    let face: FaceParams
    let spec: CharacterSpec
    /// -1 for the left eye, 1 for the right. Lashes flick outward.
    let side: Double

    var body: some View {
        let lookX = face.lookX * 2.6
        let lookY = face.lookY * 3
        let iris = spec.eyes
        ZStack {
            ZStack {
                // the white, shaded softly under the lid
                Ellipse().fill(Color.white).frame(width: 20, height: 23)
                Ellipse()
                    .fill(LinearGradient(colors: [Color.black.opacity(0.07), .clear], startPoint: .top, endPoint: .center))
                    .frame(width: 20, height: 23)

                ZStack {
                    Ellipse()
                        .fill(LinearGradient(colors: [iris.shaded(-0.4), iris.color, iris.shaded(0.28)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 15.5, height: 19)
                    Ellipse().fill(ink).frame(width: 8, height: 10.5)
                    Circle().fill(Color.white).frame(width: 4.6, height: 4.6).offset(x: 2.6, y: -4)
                    Circle().fill(Color.white.opacity(0.85)).frame(width: 2.4, height: 2.4).offset(x: -3, y: 3.6)
                }
                .offset(x: lookX, y: lookY)
                .mask(Ellipse().frame(width: 20, height: 23))

                // upper lid line, heavier toward the outer corner
                Ellipse()
                    .trim(from: 0.5, to: 1.0)
                    .stroke(ink, style: StrokeStyle(lineWidth: spec.lashes ? 3 : 2.6, lineCap: .round))
                    .frame(width: 21, height: 24)
                if spec.lashes {
                    Capsule().fill(ink).frame(width: 7, height: 2.4)
                        .rotationEffect(.degrees(side * 28 + (side > 0 ? -2 : 2)))
                        .offset(x: side * 10.2, y: -9.4)
                }
            }
            .scaleEffect(x: 1, y: max(0.06, face.eyeOpen * (1 - face.happyEyes)))
            .opacity(1 - face.happyEyes)

            HappyArc()
                .stroke(ink, style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
                .frame(width: 16, height: 7)
                .offset(y: 1)
                .opacity(face.happyEyes)
        }
    }
}

private struct HeadAssembly: View {
    let spec: CharacterSpec
    let face: FaceParams

    var body: some View {
        let skin = spec.skin
        let browColor = spec.hair.shaded(-0.18)
        let lip = Color(red: 0.74, green: 0.30, blue: 0.32)
        let mouthDark = Color(red: 0.40, green: 0.12, blue: 0.15)
        ZStack(alignment: .topLeading) {
            // ears
            Ellipse().fill(skin.shaded(-0.05)).frame(width: 11, height: 17).offset(x: 5, y: 54)
            Ellipse().fill(skin.shaded(-0.05)).frame(width: 11, height: 17).offset(x: 84, y: 54)
            Ellipse().fill(skin.shaded(-0.18).opacity(0.5)).frame(width: 4, height: 8).offset(x: 8.5, y: 58)
            Ellipse().fill(skin.shaded(-0.18).opacity(0.5)).frame(width: 4, height: 8).offset(x: 87.5, y: 58)

            // face: full cheeks, soft chin
            Ellipse()
                .fill(LinearGradient(colors: [skin.shaded(0.04), skin.color, skin.shaded(-0.08)], startPoint: .top, endPoint: .bottom))
                .frame(width: 80, height: 88)
                .offset(x: 10, y: 8)
            // shadow the hair casts on the forehead
            Ellipse()
                .fill(skin.shaded(-0.2).opacity(0.28))
                .frame(width: 72, height: 18)
                .offset(x: 14, y: 26)
                .blur(radius: 3)
                .mask(Ellipse().frame(width: 80, height: 88).offset(x: 10, y: 8))

            // cheeks, always a little warm
            let pink = Color(red: 0.95, green: 0.42, blue: 0.44)
            Ellipse().fill(pink.opacity(0.18 + 0.5 * face.blush)).frame(width: 15, height: 9).offset(x: 15, y: 72).blur(radius: 1.2)
            Ellipse().fill(pink.opacity(0.18 + 0.5 * face.blush)).frame(width: 15, height: 9).offset(x: 70, y: 72).blur(radius: 1.2)
            if spec.freckles {
                ForEach(0..<8, id: \.self) { i in
                    Circle().fill(Color(red: 0.55, green: 0.32, blue: 0.2).opacity(0.55)).frame(width: 2.4, height: 2.4)
                        .offset(x: [20, 26, 23, 29, 70, 76, 73, 67][i], y: [67, 70, 74, 66, 67, 70, 74, 66][i])
                }
            }

            // eyes
            EyeView(face: face, spec: spec, side: -1).frame(width: 22, height: 25).offset(x: 25, y: 43)
            EyeView(face: face, spec: spec, side: 1).frame(width: 22, height: 25).offset(x: 53, y: 43)

            // brows
            BrowArc().stroke(browColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 15, height: 4)
                .rotationEffect(.degrees(-face.browTilt))
                .offset(x: 28.5, y: 35 - face.browRaise)
            BrowArc().stroke(browColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 15, height: 4)
                .rotationEffect(.degrees(face.browTilt))
                .offset(x: 56.5, y: 35 - face.browRaise - face.browRaiseRight)

            // nose: a small lit bump and a soft shadow, not a blob
            Ellipse().fill(skin.shaded(-0.2).opacity(0.45)).frame(width: 7, height: 3.4).offset(x: 46.5, y: 69)
            Circle().fill(skin.shaded(0.35).opacity(0.55)).frame(width: 3.2, height: 3.2).offset(x: 48.4, y: 65)

            // mouth
            ZStack {
                MouthShape(smile: face.smile, open: face.mouthOpen)
                    .fill(mouthDark.opacity(min(1, face.mouthOpen * 6)))
                if face.mouthOpen > 0.3 {
                    Ellipse().fill(Color(red: 0.93, green: 0.45, blue: 0.5))
                        .frame(width: 12 * face.mouthWidth, height: 6)
                        .offset(y: 5)
                        .mask(MouthShape(smile: face.smile, open: face.mouthOpen))
                }
                MouthShape(smile: face.smile, open: face.mouthOpen)
                    .stroke(face.mouthOpen > 0.3 ? mouthDark : lip, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
            }
            .frame(width: 26 * face.mouthWidth, height: 16)
            .frame(width: 26, height: 16)
            .offset(x: 37, y: 76)

            // sweat
            Capsule().fill(Color(red: 0.62, green: 0.82, blue: 0.95)).frame(width: 5, height: 9)
                .offset(x: 82, y: 30).opacity(face.sweat)

            if spec.glasses {
                let frame = Color(red: 0.2, green: 0.17, blue: 0.2)
                Circle().stroke(frame, lineWidth: 2.2).frame(width: 27, height: 27).offset(x: 22.5, y: 42)
                Circle().stroke(frame, lineWidth: 2.2).frame(width: 27, height: 27).offset(x: 50.5, y: 42)
                Circle().fill(Color.white.opacity(0.06)).frame(width: 27, height: 27).offset(x: 22.5, y: 42)
                Circle().fill(Color.white.opacity(0.06)).frame(width: 27, height: 27).offset(x: 50.5, y: 42)
                Capsule().fill(frame).frame(width: 4, height: 2.2).offset(x: 48, y: 54)
            }
        }
        .frame(width: 100, height: 120, alignment: .topLeading)
    }
}

private struct FrontHair: View {
    let spec: CharacterSpec

    var body: some View {
        let hair = spec.hair
        let main = LinearGradient(colors: [hair.shaded(0.12), hair.color, hair.shaded(-0.12)], startPoint: .top, endPoint: .bottom)
        let shine = Color.white.opacity(hair.hex == 0x1F1A1D || hair.hex == 0x2B1A14 ? 0.12 : 0.16)
        // One flat tone for the long and bob pieces, so the front and back never show a seam.
        let flat = hair.shaded(-0.04)
        ZStack(alignment: .topLeading) {
            switch spec.hairStyle {
            case .short:
                HairCap(fringe: .locks).fill(main)
                FringeLocks(hair: hair)
                HairGlints().stroke(shine.opacity(1.6), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            case .buzz:
                HairCap(fringe: .high).fill(hair.shaded(-0.04)).opacity(0.92)
                shineArc(shine.opacity(0.6), x: 26, y: 4)
            case .curly:
                HairCap(fringe: .high).fill(main)
                ForEach(0..<7, id: \.self) { i in
                    Circle().fill(hair.shaded(i % 2 == 0 ? 0.06 : -0.02))
                        .frame(width: 19, height: 19)
                        .offset(x: [11, 22, 35, 50, 65, 78, 89][i] - 9.5, y: [40, 28, 20, 18, 20, 28, 40][i] - 9.5)
                }
                shineArc(shine, x: 28, y: -2)
            case .bob:
                HairBand(fringe: .locks, drop: 92).fill(flat)
                FringeLocks(hair: hair)
                HairGlints().stroke(shine.opacity(1.6), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            case .long:
                HairBand(fringe: .locks, drop: 112).fill(flat)
                FringeLocks(hair: hair)
                HairGlints().stroke(shine.opacity(1.6), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            case .bun:
                HairCap(fringe: .locks).fill(main)
                FringeLocks(hair: hair)
                HairGlints().stroke(shine.opacity(1.6), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            }
        }
        .frame(width: 100, height: 120, alignment: .topLeading)
    }

    private func shineArc(_ color: Color, x: CGFloat, y: CGFloat) -> some View {
        Capsule().fill(color).frame(width: 22, height: 3.4)
            .rotationEffect(.degrees(-16))
            .offset(x: x + 4, y: y + 10)
    }
}

private struct BackHair: View {
    let spec: CharacterSpec

    var body: some View {
        let hair = spec.hair.shaded(-0.04)
        ZStack(alignment: .topLeading) {
            switch spec.hairStyle {
            case .bob:
                RoundedRectangle(cornerRadius: 36, style: .continuous).fill(hair)
                    .frame(width: 98, height: 96).offset(x: 1, y: 2)
            case .long:
                RoundedRectangle(cornerRadius: 38, style: .continuous).fill(hair)
                    .frame(width: 96, height: 156).offset(x: 2, y: 2)
            case .curly:
                ForEach(0..<8, id: \.self) { i in
                    Circle().fill(hair)
                        .frame(width: 36, height: 36)
                        .offset(
                            x: [16, 50, 84, 6, 94, 28, 72, 50][i] - 18,
                            y: [32, 12, 32, 56, 56, 12, 12, 38][i] - 18
                        )
                }
            case .bun:
                Circle().fill(hair).frame(width: 36, height: 36).offset(x: 32, y: -20)
                Circle().fill(spec.hair.shaded(0.08)).frame(width: 36, height: 36).offset(x: 32, y: -22).opacity(0)
            case .short, .buzz:
                EmptyView()
            }
        }
        .frame(width: 100, height: 120, alignment: .topLeading)
    }
}

// MARK: - Limbs

private struct ArmView: View {
    let spec: CharacterSpec
    let isLeft: Bool
    let shoulder: Double
    let elbow: Double
    let prop: Prop

    var body: some View {
        let m: Double = isLeft ? 1 : -1
        let w = spec.build.arm + 2
        let longSleeve = spec.outfit != .tee
        let sleeve = spec.top
        let skin = spec.skin
        let edge = sleeve.shaded(-0.3).opacity(0.45)
        ZStack(alignment: .top) {
            Capsule()
                .fill(LinearGradient(colors: [sleeve.shaded(0.05), sleeve.shaded(-0.08)], startPoint: .leading, endPoint: .trailing))
                .overlay(Capsule().stroke(edge, lineWidth: 1))
                .frame(width: w + 3, height: 68)

            ZStack(alignment: .top) {
                Capsule()
                    .fill(longSleeve
                          ? AnyShapeStyle(LinearGradient(colors: [sleeve.shaded(0.05), sleeve.shaded(-0.08)], startPoint: .leading, endPoint: .trailing))
                          : AnyShapeStyle(skin.color))
                    .overlay(Capsule().stroke(longSleeve ? edge : skin.shaded(-0.3).opacity(0.4), lineWidth: 1))
                    .frame(width: w - 1, height: 62)
                if longSleeve {
                    Capsule().fill(sleeve.shaded(-0.16)).frame(width: w, height: 6).offset(y: 49)
                }
                // mitten hand with a thumb
                Circle().fill(skin.color).frame(width: w + 4, height: w + 4).offset(y: 52)
                Capsule().fill(skin.shaded(-0.04)).frame(width: 6, height: 10)
                    .rotationEffect(.degrees(isLeft ? -24 : 24))
                    .offset(x: isLeft ? (w + 4) / 2 - 1 : -((w + 4) / 2 - 1), y: 57)
                propView
            }
            .frame(width: w + 3, height: 80, alignment: .top)
            .rotationEffect(.degrees(-m * elbow), anchor: .top)
            .offset(y: 60)
        }
        .frame(width: w + 3, height: 140, alignment: .top)
        .rotationEffect(.degrees(m * shoulder), anchor: .top)
    }

    @ViewBuilder
    private var propView: some View {
        switch prop {
        case .none:
            EmptyView()
        case .suitcase:
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color(red: 0.55, green: 0.36, blue: 0.24))
                    .frame(width: 44, height: 32)
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(Color(red: 0.38, green: 0.24, blue: 0.16), lineWidth: 2)
                    .frame(width: 44, height: 32)
                Capsule().fill(Color(red: 0.84, green: 0.7, blue: 0.4)).frame(width: 4, height: 32)
                Capsule().fill(Color(red: 0.38, green: 0.24, blue: 0.16)).frame(width: 14, height: 4).offset(y: -18)
            }
            .offset(y: 84)
        case .phone:
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color(red: 0.14, green: 0.14, blue: 0.18))
                .frame(width: 13, height: 23)
                .overlay(
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(Color(red: 0.55, green: 0.85, blue: 0.9)).padding(2)
                )
                .offset(y: 56)
        case .cup:
            ZStack {
                RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Color.white).frame(width: 13, height: 16)
                Rectangle().fill(Color(red: 0.92, green: 0.45, blue: 0.42)).frame(width: 13, height: 4)
            }
            .offset(y: 62)
        }
    }
}

private struct LegView: View {
    let spec: CharacterSpec
    let angle: Double
    let isLeft: Bool

    var body: some View {
        let w = spec.build.leg + 1
        let out: CGFloat = isLeft ? -1 : 1
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: w / 2.4, style: .continuous)
                .fill(LinearGradient(colors: [spec.bottom.shaded(0.06), spec.bottom.shaded(-0.12)], startPoint: .top, endPoint: .bottom))
                .overlay(RoundedRectangle(cornerRadius: w / 2.4, style: .continuous).stroke(spec.bottom.shaded(-0.3).opacity(0.45), lineWidth: 1))
                .frame(width: w, height: 122)
            // hem
            Capsule().fill(spec.bottom.shaded(-0.18)).frame(width: w - 2, height: 4).offset(y: 106)
            // shoe: rounded toe pointing outward, with a sole
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(spec.shoes.color)
                    .frame(width: w + 14, height: 17)
                Capsule().fill(spec.shoes.shaded(-0.28)).frame(width: w + 14, height: 5).offset(y: 6)
                Capsule().fill(Color.white.opacity(0.35)).frame(width: 10, height: 3).offset(x: out * 4, y: -3)
            }
            .offset(x: out * 5, y: 110)
        }
        .frame(width: w, height: 132, alignment: .top)
        .rotationEffect(.degrees((isLeft ? 1 : -1) * angle), anchor: .top)
    }
}

// MARK: - Whole character

/// The character in a fixed 200 x 420 space. Use `CharacterView` for a scaled version.
private struct CharacterRig: View {
    let spec: CharacterSpec
    let pose: Pose
    let face: FaceParams
    let prop: Prop

    /// Big-headed, friendly proportions.
    static let headScale: CGFloat = 1.3

    var body: some View {
        let b = spec.build
        let top = spec.top
        let edge = top.shaded(-0.32).opacity(0.45)
        ZStack(alignment: .topLeading) {
            Ellipse()
                .fill(Color.black.opacity(0.16))
                .frame(width: 118, height: 14)
                .offset(x: 41, y: 395)

            Group {
                LegView(spec: spec, angle: pose.lLeg, isLeft: true)
                    .offset(x: 100 - b.leg - 3, y: 262)
                LegView(spec: spec, angle: pose.rLeg, isLeft: false)
                    .offset(x: 102, y: 262)

                ZStack(alignment: .topLeading) {
                    BackHair(spec: spec)
                        .scaleEffect(Self.headScale, anchor: UnitPoint(x: 0.5, y: 0.82))
                        .rotationEffect(.degrees(pose.headTilt), anchor: UnitPoint(x: 0.5, y: 0.95))
                        .offset(x: 50, y: 25)

                    if spec.outfit == .hoodie {
                        Ellipse().fill(top.shaded(-0.14)).frame(width: 64, height: 32).offset(x: 68, y: 128)
                    }

                    // neck
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(spec.skin.shaded(-0.1))
                        .frame(width: 24, height: 34)
                        .offset(x: 88, y: 112)

                    // torso
                    ZStack(alignment: .top) {
                        TorsoShape(shoulder: b.shoulder, waist: b.waist)
                            .fill(LinearGradient(colors: [top.shaded(0.08), top.shaded(-0.1)], startPoint: .top, endPoint: .bottom))
                        TorsoShape(shoulder: b.shoulder, waist: b.waist)
                            .fill(LinearGradient(colors: [Color.white.opacity(0.1), .clear, Color.black.opacity(0.1)], startPoint: .leading, endPoint: .trailing))
                        TorsoShape(shoulder: b.shoulder, waist: b.waist)
                            .stroke(edge, lineWidth: 1)
                        switch spec.outfit {
                        case .tee:
                            Capsule().fill(top.shaded(-0.12)).frame(width: b.waist - 6, height: 4).offset(y: 120)
                        case .hoodie:
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(top.shaded(-0.1)).frame(width: 48, height: 28).offset(y: 80)
                            Capsule().fill(Color.white.opacity(0.9)).frame(width: 2.4, height: 28).offset(x: -8, y: 14)
                            Capsule().fill(Color.white.opacity(0.9)).frame(width: 2.4, height: 28).offset(x: 8, y: 14)
                        case .jacket:
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(Color(red: 0.96, green: 0.94, blue: 0.9)).frame(width: 28, height: 114).offset(y: 8)
                            Capsule().fill(top.shaded(-0.28)).frame(width: 2, height: 122).offset(y: 6)
                            Circle().fill(top.shaded(-0.25)).frame(width: 3.5, height: 3.5).offset(x: 5, y: 44)
                            Circle().fill(top.shaded(-0.25)).frame(width: 3.5, height: 3.5).offset(x: 5, y: 68)
                        }
                        // neckline
                        Ellipse().fill(spec.skin.shaded(-0.1)).frame(width: 28, height: 17).offset(y: -6)
                        Ellipse().trim(from: 0.04, to: 0.46).stroke(top.shaded(-0.2), style: StrokeStyle(lineWidth: 2, lineCap: .round)).frame(width: 29, height: 18).offset(y: -6)
                    }
                    .frame(width: b.shoulder, height: 130)
                    .offset(x: 100 - b.shoulder / 2, y: 136)

                    HeadAssembly(spec: spec, face: face)
                        .overlay(FrontHair(spec: spec))
                        .scaleEffect(Self.headScale, anchor: UnitPoint(x: 0.5, y: 0.82))
                        .rotationEffect(.degrees(pose.headTilt), anchor: UnitPoint(x: 0.5, y: 0.95))
                        .offset(x: 50, y: 25)

                    ArmView(spec: spec, isLeft: true, shoulder: pose.lShoulder, elbow: pose.lElbow, prop: .none)
                        .offset(x: 100 - b.shoulder / 2 + 6 - (b.arm + 5) / 2, y: 150)
                    ArmView(spec: spec, isLeft: false, shoulder: pose.rShoulder, elbow: pose.rElbow, prop: prop)
                        .offset(x: 100 + b.shoulder / 2 - 6 - (b.arm + 5) / 2, y: 150)
                }
                .rotationEffect(.degrees(pose.lean), anchor: UnitPoint(x: 0.5, y: 270.0 / 420.0))
                .offset(y: -pose.lift)
            }
            .offset(y: 30)
        }
        .frame(width: 200, height: 420, alignment: .topLeading)
    }
}

/// A full-length character that scales to fit, feet on the bottom edge.
struct CharacterView: View {
    var spec: CharacterSpec
    var pose: Pose = .stand
    var expression: Expression = .neutral
    var prop: Prop = .none
    var flipped = false
    var alive = false

    @State private var blinking = false

    private var face: FaceParams {
        var f = expression.face
        if blinking { f.eyeOpen = 0 }
        return f
    }

    @ViewBuilder private var rendered: some View {
        if let image = CharacterArt.image(for: spec, expression: CharacterArt.artExpression(for: pose, expression: expression)) {
            ArtFigure(image: image, pose: pose, flipped: flipped, alive: alive)
        } else {
            rigBody
        }
    }

    var body: some View {
        rendered.accessibilityHidden(true)
    }

    private var rigBody: some View {
        GeometryReader { geo in
            let s = min(geo.size.width / 200, geo.size.height / 420)
            CharacterRig(spec: spec, pose: pose, face: face, prop: prop)
                .scaleEffect(x: flipped ? -s : s, y: s)
                .frame(width: geo.size.width, height: geo.size.height)
                .shadow(color: .black.opacity(0.22), radius: 5, x: 0, y: 3)
                .animation(.spring(response: 0.55, dampingFraction: 0.78), value: pose)
                .animation(.easeInOut(duration: 0.28), value: expression)
                .animation(.easeInOut(duration: 0.1), value: blinking)
        }
        .task(id: alive) {
            guard alive else { return }
            for _ in 0..<2 where !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64.random(in: 2_600_000_000...4_800_000_000))
                blinking = true
                try? await Task.sleep(nanoseconds: 130_000_000)
                blinking = false
            }
        }
    }
}

/// Head and shoulders, for avatars and small chips.
struct CharacterBust: View {
    var spec: CharacterSpec
    var expression: Expression = .happy
    var pose: Pose = .stand

    @ViewBuilder private var rendered: some View {
        if let image = CharacterArt.image(for: spec, expression: expression) {
            ArtBust(image: image)
        } else {
            rigBody
        }
    }

    var body: some View {
        rendered.accessibilityHidden(true)
    }

    private var rigBody: some View {
        GeometryReader { geo in
            let s = geo.size.width / 178
            CharacterRig(spec: spec, pose: pose, face: expression.face, prop: .none)
                .scaleEffect(s, anchor: .topLeading)
                .offset(x: -11 * s, y: 0)
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                .clipped()
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
