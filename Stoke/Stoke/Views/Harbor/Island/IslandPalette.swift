import CoreGraphics
import RealityKit
import UIKit

/// The harbor's colours, tuned to the "Harbor Logbook" look: warm paper, ink navy, sea blue, rope tan,
/// seafoam, and signal red used sparingly. Soft and toy-like rather than saturated.
enum IslandSwatch: Int, CaseIterable {
    case sand, sandWet, earth
    case grass, meadow, forest, grassDark
    case wood, woodLight, woodDark, driftwood
    case thatch, thatchDark
    case terracotta, slate, slateDark
    case stone, stoneDark, stoneWarm
    case plaster, paper, ink, seaBlue, seafoam, rope, red
    case leaf, leafLight, pine, palmLeaf, autumn
    case pink, yellow, white, lavender, orange
    case fish, silver, canvas
    case skin1, skin2, skin3
    case shirt1, shirt2, shirt3, shirt4, shirt5
    case brass, iron
    case gull, gullTip, shark
    case water, shallows
    /// A green that no season changes, for frogs and turtles.
    case lime

    /// Set once at launch from the date.
    static let season = IslandSeason.now

    /// Snow, blossom and turning leaves are only these few colors, so the whole island changes at once.
    var color: SIMD3<Float> {
        switch (Self.season, self) {
        case (.winter, .grass): return [0.88, 0.92, 0.95]
        case (.winter, .meadow): return [0.90, 0.93, 0.95]
        case (.winter, .forest): return [0.85, 0.90, 0.93]
        case (.winter, .grassDark): return [0.62, 0.72, 0.68]
        case (.winter, .leaf): return [0.70, 0.80, 0.80]
        case (.winter, .leafLight): return [0.86, 0.91, 0.94]
        case (.winter, .pine): return [0.24, 0.45, 0.38]
        case (.spring, .leafLight): return [0.96, 0.74, 0.79]
        case (.spring, .grass): return [0.58, 0.74, 0.40]
        case (.autumn, .leaf): return [0.80, 0.42, 0.22]
        case (.autumn, .leafLight): return [0.93, 0.68, 0.28]
        case (.autumn, .grass): return [0.66, 0.68, 0.38]
        case (.autumn, .meadow): return [0.72, 0.69, 0.42]
        case (.autumn, .forest): return [0.55, 0.59, 0.33]
        default: return usual
        }
    }

    private var usual: SIMD3<Float> {
        switch self {
        case .sand: [0.95, 0.86, 0.68]
        case .sandWet: [0.84, 0.75, 0.58]
        case .earth: [0.62, 0.47, 0.34]
        case .grass: [0.56, 0.69, 0.40]
        case .meadow: [0.66, 0.73, 0.45]
        case .forest: [0.42, 0.60, 0.36]
        case .grassDark: [0.40, 0.58, 0.32]
        case .wood: [0.60, 0.42, 0.28]
        case .woodLight: [0.78, 0.60, 0.40]
        case .woodDark: [0.40, 0.28, 0.20]
        case .driftwood: [0.70, 0.63, 0.54]
        case .thatch: [0.88, 0.72, 0.44]
        case .thatchDark: [0.74, 0.56, 0.32]
        case .terracotta: [0.80, 0.44, 0.32]
        case .slate: [0.40, 0.45, 0.54]
        case .slateDark: [0.30, 0.34, 0.43]
        case .stone: [0.77, 0.75, 0.70]
        case .stoneDark: [0.56, 0.56, 0.55]
        case .stoneWarm: [0.84, 0.78, 0.67]
        case .plaster: [0.96, 0.93, 0.86]
        case .paper: [0.95, 0.92, 0.84]
        case .ink: [0.12, 0.16, 0.23]
        case .seaBlue: [0.29, 0.50, 0.64]
        case .seafoam: [0.58, 0.81, 0.73]
        case .rope: [0.82, 0.68, 0.48]
        case .red: [0.80, 0.29, 0.24]
        case .leaf: [0.35, 0.58, 0.33]
        case .leafLight: [0.52, 0.71, 0.38]
        case .pine: [0.22, 0.44, 0.32]
        case .palmLeaf: [0.40, 0.64, 0.34]
        case .autumn: [0.86, 0.58, 0.30]
        case .pink: [0.95, 0.62, 0.66]
        case .yellow: [0.98, 0.84, 0.40]
        case .white: [0.98, 0.96, 0.92]
        case .lavender: [0.68, 0.60, 0.84]
        case .orange: [0.96, 0.64, 0.34]
        case .fish: [0.92, 0.62, 0.38]
        case .silver: [0.74, 0.78, 0.82]
        case .canvas: [0.97, 0.93, 0.83]
        case .skin1: [0.97, 0.82, 0.68]
        case .skin2: [0.80, 0.60, 0.44]
        case .skin3: [0.54, 0.38, 0.28]
        case .shirt1: [0.80, 0.40, 0.30]
        case .shirt2: [0.30, 0.50, 0.66]
        case .shirt3: [0.92, 0.76, 0.40]
        case .shirt4: [0.46, 0.64, 0.50]
        case .shirt5: [0.62, 0.44, 0.60]
        case .brass: [0.86, 0.68, 0.34]
        case .iron: [0.26, 0.27, 0.30]
        case .gull: [0.98, 0.97, 0.94]
        case .gullTip: [0.40, 0.44, 0.50]
        case .shark: [0.22, 0.29, 0.37]
        case .water: [0.30, 0.62, 0.66]
        case .shallows: [0.56, 0.82, 0.78]
        case .lime: [0.52, 0.71, 0.38]
        }
    }

    var uiColor: UIColor {
        UIColor(red: CGFloat(color.x), green: CGFloat(color.y), blue: CGFloat(color.z), alpha: 1)
    }
}

/// Which palette swatch (and which of its shades) a vertex uses, or the warm glow material.
struct IslandPaint: Equatable {
    static let shades = 7
    static let baseShade = 3
    private static let cell = 4

    let uv: SIMD2<Float>
    let slot: UInt32

    init(_ swatch: IslandSwatch, _ shade: Int = IslandPaint.baseShade) {
        let column = max(0, min(Self.shades - 1, shade))
        let width = Float(Self.shades * Self.cell)
        let height = Float(IslandSwatch.allCases.count * Self.cell)
        let u = (Float(column * Self.cell) + Float(Self.cell) / 2) / width
        let v = (Float(swatch.rawValue * Self.cell) + Float(Self.cell) / 2) / height
        uv = SIMD2(u, 1 - v)
        slot = 0
    }

    private init(uv: SIMD2<Float>, slot: UInt32) {
        self.uv = uv
        self.slot = slot
    }

    /// Lit windows and lamps.
    static let glow = IslandPaint(uv: .zero, slot: 1)
    /// Soft white sea foam (wakes).
    static let foam = IslandPaint(uv: .zero, slot: 2)

    /// Shade `k` of a swatch: darker below the base, lighter (and a touch warmer) above it.
    static func shaded(_ color: SIMD3<Float>, _ k: Int) -> SIMD3<Float> {
        let t = Float(k - baseShade)
        var c = color * (1 + t * 0.055)
        c.x += t * 0.008
        c.z -= t * 0.006
        return simd_clamp(c, .zero, .one)
    }

    static let glowColor = UIColor(red: 1.0, green: 0.84, blue: 0.52, alpha: 1)

    @MainActor static let materials: [any Material] = {
        var lit = PhysicallyBasedMaterial()
        if let texture = paletteTexture() {
            lit.baseColor = .init(tint: .white, texture: .init(texture))
        } else {
            lit.baseColor = .init(tint: IslandSwatch.wood.uiColor)
        }
        lit.roughness = .init(floatLiteral: 0.86)
        lit.metallic = .init(floatLiteral: 0)
        lit.specular = .init(floatLiteral: 0.25)
        let glow = UnlitMaterial(color: glowColor)
        return [lit, glow, foamMaterial(opacity: 0.6)]
    }()

    @MainActor static func foamMaterial(opacity: Float) -> UnlitMaterial {
        var foam = UnlitMaterial(color: UIColor(red: 0.99, green: 0.98, blue: 0.95, alpha: 1))
        foam.blending = .transparent(opacity: .init(floatLiteral: opacity))
        return foam
    }

    @MainActor private static func paletteTexture() -> TextureResource? {
        let width = shades * cell
        let height = IslandSwatch.allCases.count * cell
        var pixels = [UInt8](repeating: 255, count: width * height * 4)
        for swatch in IslandSwatch.allCases {
            for shade in 0..<shades {
                let c = shaded(swatch.color, shade)
                for y in 0..<cell {
                    for x in 0..<cell {
                        let px = shade * cell + x
                        let py = swatch.rawValue * cell + y
                        let i = (py * width + px) * 4
                        pixels[i] = UInt8(c.x * 255)
                        pixels[i + 1] = UInt8(c.y * 255)
                        pixels[i + 2] = UInt8(c.z * 255)
                    }
                }
            }
        }
        guard let image = IslandImages.cgImage(width: width, height: height, rgba: pixels) else { return nil }
        return IslandImages.texture(image, mipmaps: false)
    }
}

enum IslandImages {
    static func cgImage(width: Int, height: Int, rgba: [UInt8]) -> CGImage? {
        guard let provider = CGDataProvider(data: Data(rgba) as CFData) else { return nil }
        return CGImage(
            width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent
        )
    }

    @MainActor static func texture(_ image: CGImage, mipmaps: Bool) -> TextureResource? {
        let options = TextureResource.CreateOptions(semantic: .color, mipmapsMode: mipmaps ? .allocateAndGenerateAll : .none)
        if #available(iOS 18.0, *) {
            return try? TextureResource(image: image, options: options)
        }
        return try? TextureResource.generate(from: image, options: options)
    }
}

/// Seeded jitter for anything visible that persists: the same id always gets the same wobble.
struct IslandRandom {
    private var base: HarborRandom

    init(_ seed: String) { base = HarborRandom(seed: seed) }

    mutating func unit() -> Float { Float(base.unit()) }

    mutating func range(_ lo: Float, _ hi: Float) -> Float { lo + (hi - lo) * unit() }

    /// Symmetric jitter in -amount...amount.
    mutating func jitter(_ amount: Float) -> Float { (unit() * 2 - 1) * amount }

    mutating func chance(_ p: Float) -> Bool { unit() < p }

    mutating func pick(_ count: Int) -> Int { base.pick(below: count) }

    mutating func pick<T>(_ items: [T]) -> T { items[base.pick(below: items.count)] }

    /// A shade near the base, for colour jitter between pieces.
    mutating func shade(_ spread: Int = 2) -> Int {
        IslandPaint.baseShade + base.pick(below: spread * 2 + 1) - spread
    }
}
