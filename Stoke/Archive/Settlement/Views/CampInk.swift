import UIKit
import SpriteKit

/// Shared camp art bible — one palette, one scale grid, CoreGraphics textures.
/// Every building, pole, tree, and gatherer is drawn from here so the map reads as one set.
enum CampInk {

    // MARK: - Scale (points at 1×; textures bake @2× / @3×)

    enum Scale {
        static let grid: CGFloat = 8
        /// All plot buildings bake into this frame — keep silhouettes inside with room for shadow.
        static let building = CGSize(width: 72, height: 68)
        static let walker = CGSize(width: 30, height: 40)
        static let pole = CGSize(width: 14, height: 36)
        static let tree = CGSize(width: 40, height: 56)
        static let palm = CGSize(width: 44, height: 72)
        static let bush = CGSize(width: 28, height: 22)
        static let flower = CGSize(width: 16, height: 18)
        static let rock = CGSize(width: 36, height: 28)
        static let debris = CGSize(width: 28, height: 20)
        static let fence = CGSize(width: 40, height: 24)
        static let crate = CGSize(width: 16, height: 14)
        static let barrel = CGSize(width: 14, height: 16)
        static let lantern = CGSize(width: 12, height: 20)
        static let boat = CGSize(width: 48, height: 28)
        static let bench = CGSize(width: 28, height: 14)
        static let net = CGSize(width: 24, height: 20)
        static let sign = CGSize(width: 18, height: 22)
    }

    /// Naming bible — bump version when pixels change.
    /// `bldg-v19-{kind}-l{n}` · `env-v19-{prop}-{variant}`
    enum AssetKey {
        static let buildingVersion = "v19"
        static let envVersion = "v19"
        static func building(_ kind: BuildingKind, level: Int) -> String {
            "bldg-\(buildingVersion)-\(kind.rawValue)-l\(level)"
        }
        static func env(_ name: String, variant: Int = 0) -> String {
            "env-\(envVersion)-\(name)-\(variant)"
        }
    }

    // MARK: - Palette (warm camp, not purple / not cream-serif cliché)

    enum Ink {
        // Brighter valley daylight (Hay Day–smooth, not gloomy CoC night)
        static let skyTop = UIColor(red: 0.62, green: 0.82, blue: 0.95, alpha: 1)
        static let skyBot = UIColor(red: 0.88, green: 0.94, blue: 0.98, alpha: 1)
        static let nightSky = UIColor(red: 0.12, green: 0.16, blue: 0.28, alpha: 1)

        static let grassLight = UIColor(red: 0.52, green: 0.72, blue: 0.38, alpha: 1)
        static let grass = UIColor(red: 0.40, green: 0.62, blue: 0.32, alpha: 1)
        static let grassDeep = UIColor(red: 0.30, green: 0.50, blue: 0.26, alpha: 1)

        static let dirtLight = UIColor(red: 0.82, green: 0.68, blue: 0.48, alpha: 1)
        static let dirt = UIColor(red: 0.70, green: 0.54, blue: 0.36, alpha: 1)
        static let dirtDeep = UIColor(red: 0.52, green: 0.38, blue: 0.24, alpha: 1)

        static let wood = UIColor(red: 0.58, green: 0.40, blue: 0.26, alpha: 1)
        static let woodDeep = UIColor(red: 0.38, green: 0.24, blue: 0.14, alpha: 1)
        static let woodPale = UIColor(red: 0.72, green: 0.54, blue: 0.36, alpha: 1)
        static let rope = UIColor(red: 0.78, green: 0.66, blue: 0.42, alpha: 1)

        static let stone = UIColor(red: 0.72, green: 0.66, blue: 0.54, alpha: 1) // sandy beige stone
        static let stoneDeep = UIColor(red: 0.52, green: 0.46, blue: 0.36, alpha: 1)
        static let stoneLite = UIColor(red: 0.86, green: 0.80, blue: 0.68, alpha: 1)

        // Whitewash walls + terracotta roofs (Mediterranean cove)
        static let canvas = UIColor(red: 0.95, green: 0.93, blue: 0.88, alpha: 1)
        static let canvasShade = UIColor(red: 0.86, green: 0.82, blue: 0.74, alpha: 1)
        static let terracotta = UIColor(red: 0.78, green: 0.38, blue: 0.26, alpha: 1)
        static let terracottaDeep = UIColor(red: 0.58, green: 0.26, blue: 0.18, alpha: 1)
        static let teal = UIColor(red: 0.22, green: 0.52, blue: 0.58, alpha: 1)
        static let tealMuted = UIColor(red: 0.40, green: 0.62, blue: 0.66, alpha: 1)
        static let awning = UIColor(red: 0.86, green: 0.42, blue: 0.32, alpha: 1)
        static let awningAlt = UIColor(red: 0.92, green: 0.78, blue: 0.42, alpha: 1)

        static let shirt = UIColor(red: 0.28, green: 0.48, blue: 0.46, alpha: 1)
        static let skin = UIColor(red: 0.92, green: 0.74, blue: 0.56, alpha: 1)
        static let hair = UIColor(red: 0.30, green: 0.18, blue: 0.12, alpha: 1)
        static let pants = UIColor(red: 0.38, green: 0.26, blue: 0.18, alpha: 1)

        static let leaf = UIColor(red: 0.28, green: 0.46, blue: 0.26, alpha: 1)
        static let leafLight = UIColor(red: 0.40, green: 0.58, blue: 0.32, alpha: 1)
        /// Soft contact only — strong ellipses read as “loading rings” under every prop.
        static let shadow = UIColor(white: 0, alpha: 0.10)
    }

    // MARK: - Texture cache

    private static var cache: [String: SKTexture] = [:]
    private static var imageCache: [String: UIImage] = [:]
    private static let lock = NSLock()

    static func renderedImage(key: String, size: CGSize, draw: @escaping (CGContext, CGRect) -> Void) -> UIImage {
        lock.lock()
        defer { lock.unlock() }
        if let hit = imageCache[key] { return hit }
        let format = UIGraphicsImageRendererFormat.default()
        format.opaque = false
        format.scale = UIScreen.main.scale
        let image = UIGraphicsImageRenderer(size: size, format: format).image { renderer in
            let ctx = renderer.cgContext
            ctx.clear(CGRect(origin: .zero, size: size))
            draw(ctx, CGRect(origin: .zero, size: size))
        }
        imageCache[key] = image
        return image
    }

    static func texture(key: String, size: CGSize, draw: @escaping (CGContext, CGRect) -> Void) -> SKTexture {
        lock.lock()
        if let hit = cache[key] {
            lock.unlock()
            return hit
        }
        lock.unlock()
        let image = renderedImage(key: key, size: size, draw: draw)
        lock.lock()
        defer { lock.unlock() }
        if let hit = cache[key] { return hit }
        let tex = SKTexture(image: image)
        tex.filteringMode = .linear
        cache[key] = tex
        return tex
    }

    static func clearCache() {
        lock.lock(); cache.removeAll(); imageCache.removeAll(); lock.unlock()
    }

    /// Writes a contact-sheet of every building (gameplay frame size) for visual QA.
    @MainActor
    static func exportBuildingSheetToDocuments() -> URL? {
        let kinds = BuildingKind.allCases
        let cell = Scale.building
        let cols = 5
        let rows = Int(ceil(Double(kinds.count) / Double(cols)))
        let pad: CGFloat = 10
        let labelH: CGFloat = 14
        let size = CGSize(
            width: CGFloat(cols) * (cell.width + pad) + pad,
            height: CGFloat(rows) * (cell.height + pad + labelH) + pad
        )
        let format = UIGraphicsImageRendererFormat.default()
        format.opaque = true
        format.scale = 2
        let sheet = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            UIColor(red: 0.45, green: 0.72, blue: 0.78, alpha: 1).setFill()
            UIBezierPath(rect: CGRect(origin: .zero, size: size)).fill()
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 9, weight: .semibold),
                .foregroundColor: UIColor(white: 0.12, alpha: 1),
            ]
            for (i, kind) in kinds.enumerated() {
                let c = i % cols
                let r = i / cols
                let origin = CGPoint(
                    x: pad + CGFloat(c) * (cell.width + pad),
                    y: pad + CGFloat(r) * (cell.height + pad + labelH)
                )
                let img = buildingImage(kind: kind, level: kind == .cabin || kind == .cottage ? 3 : max(1, 2))
                img.draw(in: CGRect(origin: origin, size: cell))
                (kind.title as NSString).draw(at: CGPoint(x: origin.x, y: origin.y + cell.height + 1), withAttributes: attrs)
            }
        }
        guard let data = sheet.pngData() else { return nil }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("stoke-building-sheet-v17.png")
        try? data.write(to: url)
        // Also dump individuals for silhouette checks
        for kind in kinds {
            if let d = buildingImage(kind: kind, level: 2).pngData() {
                let u = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                    .appendingPathComponent("bldg-\(kind.rawValue).png")
                try? d.write(to: u)
            }
        }
        return url
    }

    /// Same pixels as the camp map — used by SwiftUI sheets / upgrade cards.
    static func buildingImage(kind: BuildingKind, level: Int) -> UIImage {
        let key = AssetKey.building(kind, level: level)
        return renderedImage(key: key, size: Scale.building) { ctx, rect in
            paintContactShadow(ctx, in: rect)
            drawBuilding(kind: kind, level: level, ctx: ctx, rect: rect)
        }
    }


    // MARK: - Surface detail (procedural — no AI bitmaps)

    /// Value noise 0...1
    private static func noise(_ x: CGFloat, _ y: CGFloat, seed: UInt32 = 0) -> CGFloat {
        var n = UInt32(truncatingIfNeeded: Int(x) &* 374761393 &+ Int(y) &* 668265263 &+ Int(seed))
        n = (n ^ (n >> 13)) &* 1274126177
        return CGFloat(n % 10000) / 10000
    }

    private static func fbm(_ x: CGFloat, _ y: CGFloat, seed: UInt32 = 0) -> CGFloat {
        var v: CGFloat = 0
        var a: CGFloat = 0.5
        var f: CGFloat = 1
        for i in 0..<4 {
            v += a * noise(x * f, y * f, seed: seed &+ UInt32(i * 97))
            a *= 0.5
            f *= 2
        }
        return v
    }

    /// Soft wood wash — grain clipped to the wall bounds.
    private static func fillWoodGrain(_ ctx: CGContext, in rect: CGRect, pale: UIColor, mid: UIColor, deep: UIColor, seed: UInt32 = 1) {
        ctx.saveGState()
        ctx.addPath(UIBezierPath(roundedRect: rect, cornerRadius: 1.5).cgPath)
        ctx.clip()
        let grad = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: [pale.cgColor, mid.cgColor, deep.withAlphaComponent(0.92).cgColor] as CFArray,
            locations: [0, 0.55, 1]
        )!
        ctx.drawLinearGradient(grad, start: CGPoint(x: rect.minX, y: rect.minY), end: CGPoint(x: rect.maxX, y: rect.minY), options: [])
        ctx.setStrokeColor(deep.withAlphaComponent(0.16).cgColor)
        ctx.setLineWidth(0.7)
        ctx.setLineCap(.round)
        for i in 0..<3 {
            let t = (CGFloat(i) + 0.5) / 3
            let x = rect.minX + t * rect.width + (noise(CGFloat(i), 2, seed: seed) - 0.5) * 1.2
            ctx.move(to: CGPoint(x: x, y: rect.minY + 1.5))
            ctx.addLine(to: CGPoint(x: x + (noise(CGFloat(i), 5, seed: seed) - 0.5) * 0.8, y: rect.maxY - 1.5))
            ctx.strokePath()
        }
        // Soft top highlight
        ctx.setFillColor(UIColor.white.withAlphaComponent(0.08).cgColor)
        ctx.fill(CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: 2.5))
        ctx.restoreGState()
    }

    /// Horizontal log courses clipped to the wall.
    private static func fillLogCourses(_ ctx: CGContext, in rect: CGRect) {
        ctx.saveGState()
        ctx.addPath(UIBezierPath(roundedRect: rect, cornerRadius: 2).cgPath)
        ctx.clip()
        let rows = max(Int(rect.height / 5.5), 3)
        let rowH = rect.height / CGFloat(rows)
        for i in 0..<rows {
            let y = rect.minY + CGFloat(i) * rowH
            let band = CGRect(x: rect.minX, y: y + 0.4, width: rect.width, height: rowH - 0.8)
            let pale = i % 2 == 0 ? Ink.woodPale : Ink.wood
            ctx.setFillColor(pale.cgColor)
            ctx.fill(band)
            ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.35).cgColor)
            ctx.setLineWidth(0.8)
            ctx.move(to: CGPoint(x: rect.minX + 1, y: band.maxY))
            ctx.addLine(to: CGPoint(x: rect.maxX - 1, y: band.maxY))
            ctx.strokePath()
            // End-grain discs on left edge only
            ctx.setFillColor(Ink.wood.cgColor)
            ctx.fillEllipse(in: CGRect(x: rect.minX + 0.5, y: y + rowH * 0.15, width: rowH * 0.7, height: rowH * 0.7))
            ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.5).cgColor)
            ctx.setLineWidth(0.5)
            ctx.strokeEllipse(in: CGRect(x: rect.minX + 0.5, y: y + rowH * 0.15, width: rowH * 0.7, height: rowH * 0.7))
        }
        ctx.restoreGState()
    }

    /// Masonry courses with offset bricks, clipped.
    private static func fillMasonry(_ ctx: CGContext, in rect: CGRect) {
        ctx.saveGState()
        ctx.addPath(UIBezierPath(roundedRect: rect, cornerRadius: 2).cgPath)
        ctx.clip()
        ctx.setFillColor(Ink.stone.cgColor)
        ctx.fill(rect)
        fillStoneSpeckles(ctx, in: rect)
        let rowH: CGFloat = 5.5
        var y = rect.minY + 1
        var row = 0
        while y < rect.maxY - 2 {
            let offset: CGFloat = row % 2 == 0 ? 0 : 4
            var x = rect.minX + offset
            while x < rect.maxX - 2 {
                let bw = 7 + CGFloat((row + Int(x)) % 3)
                ctx.setStrokeColor(Ink.stoneDeep.withAlphaComponent(0.4).cgColor)
                ctx.setLineWidth(0.6)
                ctx.stroke(CGRect(x: x, y: y, width: min(bw, rect.maxX - x - 1), height: rowH - 1))
                x += bw + 1
            }
            y += rowH
            row += 1
        }
        ctx.restoreGState()
    }

    private static func fillBark(_ ctx: CGContext, in rect: CGRect, level: Int) {
        let pale = level >= 3 ? Ink.stone : Ink.woodPale
        let mid = level >= 3 ? Ink.stone : Ink.wood
        let deep = level >= 3 ? Ink.stoneDeep : Ink.woodDeep
        fillWoodGrain(ctx, in: rect, pale: pale, mid: mid, deep: deep, seed: UInt32(11 + level))
        // One soft highlight edge
        ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.12).cgColor)
        ctx.setLineWidth(1.2)
        ctx.move(to: CGPoint(x: rect.minX + 1.5, y: rect.minY + 2))
        ctx.addLine(to: CGPoint(x: rect.minX + 1.5, y: rect.maxY - 2))
        ctx.strokePath()
    }

    private static func fillStoneSpeckles(_ ctx: CGContext, in rect: CGRect) {
        var rng = Seeded(seed: 77)
        for _ in 0..<max(Int(rect.width * rect.height / 80), 3) {
            let x = rect.minX + CGFloat(rng.next()) * rect.width
            let y = rect.minY + CGFloat(rng.next()) * rect.height
            ctx.setFillColor(UIColor(white: 1, alpha: 0.08 + rng.next() * 0.1).cgColor)
            let s = 1.0 + CGFloat(rng.next()) * 1.6
            ctx.fillEllipse(in: CGRect(x: x, y: y, width: s, height: s * 0.7))
        }
    }

    private static func fillCanvasWeave(_ ctx: CGContext, in rect: CGRect) {
        // Soft shade only — no grid weave
        ctx.setFillColor(Ink.canvasShade.withAlphaComponent(0.12).cgColor)
        ctx.fill(CGRect(x: rect.midX, y: rect.minY, width: rect.width * 0.35, height: rect.height))
    }

    // MARK: - Ground / Water

    static func groundTexture(size: CGSize, night: Bool, alpine: Bool) -> SKTexture {
        // Shore world always uses water — never the old snow “alpine camp.”
        _ = alpine
        return waterTexture(size: size, night: night)
    }

    /// Full-bleed Aegean cove water — turquoise shallow → deep channel.
    static func waterTexture(size: CGSize, night: Bool) -> SKTexture {
        texture(key: "water-v4-med-\(Int(size.width))x\(Int(size.height))-\(night)", size: size) { ctx, rect in
            let deep = night
                ? UIColor(red: 0.04, green: 0.12, blue: 0.28, alpha: 1)
                : UIColor(red: 0.06, green: 0.32, blue: 0.52, alpha: 1)
            let mid = night
                ? UIColor(red: 0.08, green: 0.22, blue: 0.38, alpha: 1)
                : UIColor(red: 0.12, green: 0.55, blue: 0.62, alpha: 1)
            let shallow = night
                ? UIColor(red: 0.14, green: 0.32, blue: 0.44, alpha: 1)
                : UIColor(red: 0.35, green: 0.78, blue: 0.82, alpha: 1)
            let grad = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [shallow.cgColor, mid.cgColor, deep.cgColor] as CFArray,
                locations: [0, 0.45, 1]
            )!
            ctx.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: rect.height), options: [])

            // Soft depth patches
            var rng = Seeded(seed: 21)
            for _ in 0..<10 {
                let px = CGFloat(rng.next()) * rect.width
                let py = CGFloat(rng.next()) * rect.height
                let s = 40 + CGFloat(rng.next()) * 80
                ctx.setFillColor(deep.withAlphaComponent(night ? 0.12 : 0.10).cgColor)
                ctx.fillEllipse(in: CGRect(x: px, y: py, width: s, height: s * 0.45))
            }
            // Ripple arcs
            for _ in 0..<max(Int(rect.width * rect.height / 2200), 14) {
                let px = CGFloat(rng.next()) * rect.width
                let py = CGFloat(rng.next()) * rect.height
                let w = 22 + CGFloat(rng.next()) * 48
                ctx.setStrokeColor(UIColor.white.withAlphaComponent(night ? 0.05 : 0.12).cgColor)
                ctx.setLineWidth(1.0)
                ctx.move(to: CGPoint(x: px, y: py))
                ctx.addQuadCurve(
                    to: CGPoint(x: px + w, y: py + 1.5),
                    control: CGPoint(x: px + w * 0.5, y: py - 5)
                )
                ctx.strokePath()
            }
            // Specular flecks
            for _ in 0..<12 {
                let px = CGFloat(rng.next()) * rect.width
                let py = CGFloat(rng.next()) * rect.height * 0.7
                ctx.setFillColor(UIColor.white.withAlphaComponent(night ? 0.08 : 0.16).cgColor)
                ctx.fillEllipse(in: CGRect(x: px, y: py, width: 2.5, height: 1.4))
            }
        }
    }

    /// Soft sand bank with alpha fade toward the water edge (top of texture = wet/transparent).
    static func shoreBankTexture(size: CGSize) -> SKTexture {
        texture(key: "shore-v4-med-\(Int(size.width))x\(Int(size.height))", size: size) { ctx, rect in
            let dry = UIColor(red: 0.90, green: 0.82, blue: 0.62, alpha: 1)
            let wet = UIColor(red: 0.62, green: 0.54, blue: 0.40, alpha: 0.0)
            let mid = UIColor(red: 0.82, green: 0.72, blue: 0.52, alpha: 0.75)
            let grad = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [wet.cgColor, mid.cgColor, dry.cgColor] as CFArray,
                locations: [0, 0.35, 1]
            )!
            // Top = waterline fade, bottom = solid beach
            ctx.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: rect.height), options: [])
            var rng = Seeded(seed: 8)
            for _ in 0..<14 {
                let px = CGFloat(rng.next()) * rect.width
                let py = rect.height * (0.35 + CGFloat(rng.next()) * 0.55)
                let a = 0.08 + CGFloat(rng.next()) * 0.18
                ctx.setFillColor(UIColor(red: 0.50, green: 0.40, blue: 0.28, alpha: a).cgColor)
                ctx.fillEllipse(in: CGRect(x: px, y: py, width: 10 + CGFloat(rng.next()) * 22, height: 4 + CGFloat(rng.next()) * 5))
            }
            // Pebbles near the dry band
            for _ in 0..<10 {
                let px = 4 + CGFloat(rng.next()) * (rect.width - 8)
                let py = rect.height * (0.55 + CGFloat(rng.next()) * 0.35)
                ctx.setFillColor(UIColor(red: 0.55, green: 0.50, blue: 0.42, alpha: 0.45).cgColor)
                ctx.fillEllipse(in: CGRect(x: px, y: py, width: 2 + CGFloat(rng.next()) * 2.5, height: 1.5 + CGFloat(rng.next()) * 1.5))
            }
        }
    }

    static func snowTexture(size: CGSize, night: Bool) -> SKTexture {
        texture(key: "snow-v5-\(Int(size.width))x\(Int(size.height))-\(night)", size: size) { ctx, rect in
            let top = night ? UIColor(red: 0.22, green: 0.26, blue: 0.34, alpha: 1) : UIColor(red: 0.92, green: 0.95, blue: 0.98, alpha: 1)
            let bot = night ? UIColor(red: 0.16, green: 0.18, blue: 0.24, alpha: 1) : UIColor(red: 0.78, green: 0.84, blue: 0.90, alpha: 1)
            let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [top.cgColor, bot.cgColor] as CFArray, locations: [0, 1])!
            ctx.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: rect.height), options: [])
            var rng = Seeded(seed: 55)
            for _ in 0..<max(Int(rect.width * rect.height / 5000), 6) {
                let px = CGFloat(rng.next()) * rect.width
                let py = CGFloat(rng.next()) * rect.height
                let s = 20 + CGFloat(rng.next()) * 40
                ctx.setFillColor(UIColor.white.withAlphaComponent(night ? 0.08 : 0.35).cgColor)
                ctx.fillEllipse(in: CGRect(x: px, y: py, width: s, height: s * 0.4))
            }
        }
    }

    static func grassTexture(size: CGSize, night: Bool) -> SKTexture {
        texture(key: "grass-v6-\(Int(size.width))x\(Int(size.height))-\(night)", size: size) { ctx, rect in
            let colors = night
                ? [Ink.grassDeep.cgColor, UIColor(red: 0.14, green: 0.20, blue: 0.16, alpha: 1).cgColor]
                : [Ink.grassLight.cgColor, Ink.grass.cgColor, Ink.grassDeep.cgColor]
            let space = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: night ? [0, 1] : [0, 0.55, 1])!
            ctx.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: rect.height), options: [])

            // Soft patches only — readable at a glance
            var rng = Seeded(seed: 42)
            let patches = max(Int(rect.width * rect.height / 4500), 8)
            for _ in 0..<patches {
                let px = CGFloat(rng.next()) * rect.width
                let py = CGFloat(rng.next()) * rect.height
                let s = 18 + CGFloat(rng.next()) * 28
                ctx.setFillColor((rng.next() > 0.5 ? Ink.grassLight : Ink.grassDeep).withAlphaComponent(night ? 0.12 : 0.16).cgColor)
                ctx.fillEllipse(in: CGRect(x: px, y: py, width: s, height: s * 0.55))
            }
        }
    }

    static func skyTexture(size: CGSize, night: Bool, alpine: Bool = false) -> SKTexture {
        texture(key: "sky-v6-\(Int(size.width))x\(Int(size.height))-\(night)-\(alpine)", size: size) { ctx, rect in
            let top = night ? Ink.nightSky : (alpine ? UIColor(red: 0.62, green: 0.78, blue: 0.92, alpha: 1) : Ink.skyTop)
            let bot = night ? UIColor(red: 0.18, green: 0.22, blue: 0.34, alpha: 1) : (alpine ? UIColor(red: 0.88, green: 0.92, blue: 0.96, alpha: 1) : Ink.skyBot)
            let grad = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [top.cgColor, bot.cgColor] as CFArray,
                locations: [0, 1]
            )!
            ctx.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: rect.height), options: [])
            if night {
                ctx.setFillColor(UIColor.white.withAlphaComponent(0.7).cgColor)
                var rng = Seeded(seed: 7)
                for _ in 0..<18 {
                    let x = CGFloat(rng.next()) * rect.width
                    let y = CGFloat(rng.next()) * rect.height * 0.55
                    let r = 0.6 + CGFloat(rng.next()) * 1.2
                    ctx.fillEllipse(in: CGRect(x: x, y: y, width: r, height: r))
                }
            }
        }
    }

    static func dirtYardTexture(size: CGSize) -> SKTexture {
        // Full rectangle — rounded clip left snow triangles at fence corners.
        texture(key: "dirt-v7-\(Int(size.width))x\(Int(size.height))", size: size) { ctx, rect in
            let grad = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [Ink.dirtLight.cgColor, Ink.dirt.cgColor, Ink.dirtDeep.cgColor] as CFArray,
                locations: [0, 0.45, 1]
            )!
            ctx.drawRadialGradient(
                grad,
                startCenter: CGPoint(x: rect.midX, y: rect.midY * 0.9),
                startRadius: 4,
                endCenter: CGPoint(x: rect.midX, y: rect.midY),
                endRadius: max(rect.width, rect.height) * 0.75,
                options: [.drawsAfterEndLocation]
            )

            var rng = Seeded(seed: 99)
            // Soft worn patches
            for _ in 0..<6 {
                let px = 10 + CGFloat(rng.next()) * (rect.width - 20)
                let py = 10 + CGFloat(rng.next()) * (rect.height - 20)
                let s = 14 + CGFloat(rng.next()) * 22
                ctx.setFillColor(Ink.dirtDeep.withAlphaComponent(0.12).cgColor)
                ctx.fillEllipse(in: CGRect(x: px, y: py, width: s, height: s * 0.5))
            }
            // A few pebbles
            for _ in 0..<max(Int(rect.width * rect.height / 1200), 4) {
                let px = 6 + CGFloat(rng.next()) * (rect.width - 12)
                let py = 6 + CGFloat(rng.next()) * (rect.height - 12)
                let s = 1.5 + CGFloat(rng.next()) * 2
                ctx.setFillColor(Ink.stone.withAlphaComponent(0.4).cgColor)
                ctx.fillEllipse(in: CGRect(x: px, y: py, width: s, height: s * 0.7))
            }
        }
    }

    // MARK: - Tower / Pole

    static func towerTexture(level: Int) -> SKTexture {
        let size = CGSize(width: 22, height: 36)
        return texture(key: "tower-v5-l\(level)", size: size) { ctx, rect in
            ctx.setFillColor(Ink.shadow.cgColor)
            ctx.fillEllipse(in: CGRect(x: 3, y: rect.height - 4, width: 16, height: 3))
            // Stone base
            let base = CGRect(x: 3, y: rect.height - 16, width: 16, height: 12)
            roundRect(ctx, base, 2, level >= 3 ? Ink.stone : Ink.wood, Ink.woodDeep)
            if level >= 3 { fillStoneSpeckles(ctx, in: base) }
            // Upper keep
            let keep = CGRect(x: 5, y: 8, width: 12, height: 14)
            roundRect(ctx, keep, 1.5, level >= 3 ? Ink.stoneDeep : Ink.woodPale, Ink.woodDeep)
            // Crenellations
            ctx.setFillColor((level >= 3 ? Ink.stone : Ink.woodDeep).cgColor)
            for i in 0..<3 {
                ctx.fill(CGRect(x: 5 + CGFloat(i) * 4, y: 4, width: 3, height: 5))
            }
            // Banner stub
            ctx.setFillColor(Ink.terracotta.cgColor)
            ctx.fill(CGRect(x: 15, y: 10, width: 5, height: 4))
        }
    }

    static func poleTexture(level: Int) -> SKTexture {
        let size = Scale.pole
        return texture(key: "pole-v4-l\(level)", size: size) { ctx, rect in
            let tip = level >= 5 ? UIColor(red: 0.92, green: 0.76, blue: 0.30, alpha: 1) : (level >= 3 ? Ink.stone : Ink.woodPale)

            ctx.setFillColor(Ink.shadow.cgColor)
            ctx.fillEllipse(in: CGRect(x: 2, y: rect.height - 4, width: rect.width - 4, height: 3))

            let stem = CGRect(x: rect.width * 0.18, y: 7, width: rect.width * 0.64, height: rect.height - 10)
            let stemPath = UIBezierPath(roundedRect: stem, cornerRadius: stem.width * 0.35)
            ctx.saveGState()
            ctx.addPath(stemPath.cgPath)
            ctx.clip()
            fillBark(ctx, in: stem, level: level)
            ctx.restoreGState()

            // Tip
            ctx.setFillColor(tip.cgColor)
            ctx.move(to: CGPoint(x: rect.midX, y: 1))
            ctx.addLine(to: CGPoint(x: stem.maxX + 1, y: 9))
            ctx.addLine(to: CGPoint(x: stem.minX - 1, y: 9))
            ctx.closePath()
            ctx.fillPath()
            ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.35).cgColor)
            ctx.setLineWidth(0.6)
            ctx.move(to: CGPoint(x: rect.midX - 1, y: 3))
            ctx.addLine(to: CGPoint(x: rect.midX + 0.5, y: 8))
            ctx.strokePath()

            // Rope bands with twist
            let band = level >= 3 ? Ink.stone : Ink.rope
            for by in [stem.minY + 6, stem.maxY - 10] as [CGFloat] {
                ctx.setFillColor(band.cgColor)
                ctx.fill(CGRect(x: stem.minX - 1.5, y: by, width: stem.width + 3, height: 2.4))
                ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.35).cgColor)
                ctx.setLineWidth(0.6)
                ctx.move(to: CGPoint(x: stem.minX, y: by + 0.4))
                ctx.addLine(to: CGPoint(x: stem.maxX, y: by + 1.8))
                ctx.strokePath()
            }
        }
    }

    // MARK: - Buildings

    static func buildingTexture(kind: BuildingKind, level: Int) -> SKTexture {
        let key = AssetKey.building(kind, level: level)
        return texture(key: key, size: Scale.building) { ctx, rect in
            paintContactShadow(ctx, in: rect)
            drawBuilding(kind: kind, level: level, ctx: ctx, rect: rect)
        }
    }

    /// Cold ring before the first spark — stone circle, ash, charred logs (isometric-ish).
    static func coldBeaconTexture() -> SKTexture {
        texture(key: "bldg-v19-cold-hearth", size: Scale.building) { ctx, rect in
            paintContactShadow(ctx, in: rect)
            let cx = rect.midX
            let baseY = rect.height - 10
            ctx.setFillColor(Ink.dirtLight.withAlphaComponent(0.45).cgColor)
            ctx.fill(CGRect(x: cx - 14, y: baseY + 1, width: 28, height: 3))
            // Isometric stone ring
            for i in 0..<8 {
                let a = CGFloat(i) / 8 * .pi * 2 - 0.3
                let sx = cx + cos(a) * 15
                let sy = baseY + sin(a) * 5.5
                ctx.setFillColor((i % 2 == 0 ? Ink.stone : Ink.stoneDeep).cgColor)
                ctx.fillEllipse(in: CGRect(x: sx - 4.5, y: sy - 3, width: 9, height: 6))
            }
            // Charred logs crossed
            ctx.saveGState()
            ctx.translateBy(x: cx, y: baseY - 6)
            ctx.rotate(by: 0.45)
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: -12, y: -2, width: 24, height: 4))
            ctx.restoreGState()
            ctx.saveGState()
            ctx.translateBy(x: cx, y: baseY - 7)
            ctx.rotate(by: -0.55)
            ctx.setFillColor(UIColor(red: 0.22, green: 0.14, blue: 0.10, alpha: 1).cgColor)
            ctx.fill(CGRect(x: -11, y: -2, width: 22, height: 3.5))
            ctx.restoreGState()
            // Ash
            ctx.setFillColor(UIColor.white.withAlphaComponent(0.22).cgColor)
            ctx.fillEllipse(in: CGRect(x: cx - 7, y: baseY - 5, width: 14, height: 5))
            ctx.setFillColor(UIColor(white: 0.35, alpha: 0.35).cgColor)
            ctx.fillEllipse(in: CGRect(x: cx - 3, y: baseY - 8, width: 5, height: 3))
        }
    }

    /// Collapsed foundation / stakes for a roof that isn't raised yet — reads as wreckage, not a ghost circle.
    static func ruinPadTexture(kind: BuildingKind) -> SKTexture {
        if kind == .shelter {
            return damagedShelterTexture()
        }
        return texture(key: "ruin-v4-iso-\(kind.rawValue)", size: Scale.building) { ctx, rect in
            paintContactShadow(ctx, in: rect)
            let cx = rect.midX
            let base = rect.height - 11
            // Broken stone foundation diamond
            let foundation = UIBezierPath()
            foundation.move(to: CGPoint(x: cx, y: base - 4))
            foundation.addLine(to: CGPoint(x: cx + 18, y: base + 2))
            foundation.addLine(to: CGPoint(x: cx, y: base + 6))
            foundation.addLine(to: CGPoint(x: cx - 18, y: base + 2))
            foundation.close()
            ctx.setFillColor(Ink.stone.withAlphaComponent(0.85).cgColor)
            ctx.addPath(foundation.cgPath)
            ctx.fillPath()
            // Collapsed wall chunk
            ctx.setFillColor(Ink.canvasShade.cgColor)
            ctx.fill(CGRect(x: cx - 16, y: base - 16, width: 18, height: 12))
            ctx.setFillColor(Ink.terracottaDeep.cgColor)
            ctx.fill(CGRect(x: cx - 17, y: base - 19, width: 20, height: 4))
            // Broken roof plank at an angle
            ctx.saveGState()
            ctx.translateBy(x: cx + 6, y: base - 14)
            ctx.rotate(by: 0.55)
            ctx.setFillColor(Ink.woodPale.cgColor)
            ctx.fill(CGRect(x: -14, y: -2, width: 28, height: 4))
            ctx.restoreGState()
            // Standing stake + snapped stake
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: cx - 20, y: base - 22, width: 3, height: 18))
            ctx.saveGState()
            ctx.translateBy(x: cx + 16, y: base - 6)
            ctx.rotate(by: -0.9)
            ctx.fill(CGRect(x: 0, y: 0, width: 3, height: 12))
            ctx.restoreGState()
            // Rubble
            ctx.setFillColor(Ink.stoneDeep.cgColor)
            ctx.fillEllipse(in: CGRect(x: cx - 6, y: base - 3, width: 5, height: 3.5))
            ctx.fillEllipse(in: CGRect(x: cx + 4, y: base - 2, width: 4, height: 3))
            _ = kind
        }
    }

    /// Damaged wooden lean-to — readable silhouette for the abandoned cove start.
    static func damagedShelterTexture() -> SKTexture {
        texture(key: "ruin-v5-damaged-shelter", size: Scale.building) { ctx, rect in
            paintContactShadow(ctx, in: rect)
            let cx = rect.midX
            let base = rect.height - 10

            // Partial floor planks (isometric diamond)
            let floor = UIBezierPath()
            floor.move(to: CGPoint(x: cx, y: base - 5))
            floor.addLine(to: CGPoint(x: cx + 20, y: base + 1))
            floor.addLine(to: CGPoint(x: cx, y: base + 5))
            floor.addLine(to: CGPoint(x: cx - 20, y: base + 1))
            floor.close()
            ctx.setFillColor(Ink.wood.withAlphaComponent(0.9).cgColor)
            ctx.addPath(floor.cgPath)
            ctx.fillPath()
            ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.35).cgColor)
            ctx.setLineWidth(0.8)
            ctx.move(to: CGPoint(x: cx - 10, y: base - 1))
            ctx.addLine(to: CGPoint(x: cx + 8, y: base + 2))
            ctx.strokePath()

            // Standing rear posts
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: cx - 16, y: base - 28, width: 3.5, height: 24))
            ctx.fill(CGRect(x: cx + 10, y: base - 26, width: 3.5, height: 22))

            // Collapsed front post (leaning)
            ctx.saveGState()
            ctx.translateBy(x: cx - 6, y: base - 4)
            ctx.rotate(by: 0.85)
            ctx.fill(CGRect(x: 0, y: -18, width: 3, height: 18))
            ctx.restoreGState()

            // Sagging roof panel still on the posts
            let roof = UIBezierPath()
            roof.move(to: CGPoint(x: cx - 18, y: base - 26))
            roof.addLine(to: CGPoint(x: cx + 4, y: base - 32))
            roof.addLine(to: CGPoint(x: cx + 16, y: base - 22))
            roof.addLine(to: CGPoint(x: cx - 4, y: base - 16))
            roof.close()
            ctx.setFillColor(Ink.woodPale.cgColor)
            ctx.addPath(roof.cgPath)
            ctx.fillPath()
            ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.4).cgColor)
            ctx.setLineWidth(1)
            ctx.addPath(roof.cgPath)
            ctx.strokePath()

            // Fallen roof plank on the sand
            ctx.saveGState()
            ctx.translateBy(x: cx + 12, y: base - 6)
            ctx.rotate(by: -0.4)
            ctx.setFillColor(Ink.wood.cgColor)
            ctx.fill(CGRect(x: -14, y: -2, width: 28, height: 3.5))
            ctx.restoreGState()

            // Torn canvas scrap
            ctx.setFillColor(Ink.canvas.withAlphaComponent(0.85).cgColor)
            ctx.fill(CGRect(x: cx + 2, y: base - 14, width: 10, height: 7))
            ctx.setStrokeColor(Ink.rope.cgColor)
            ctx.setLineWidth(1)
            ctx.move(to: CGPoint(x: cx + 4, y: base - 14))
            ctx.addLine(to: CGPoint(x: cx - 2, y: base - 22))
            ctx.strokePath()
        }
    }

    // MARK: - Coastal props (modular, reusable)

    /// Palm — readable tropical fan silhouette (not a pine / not a stick).
    static func palmTexture(variant: Int) -> SKTexture {
        texture(key: "palm-v3-\(variant)", size: Scale.palm) { ctx, rect in
            let cx = rect.midX
            let lean: CGFloat = variant.isMultiple(of: 2) ? 5 : -4
            ctx.setFillColor(Ink.shadow.cgColor)
            ctx.fillEllipse(in: CGRect(x: cx - 11, y: rect.height - 5, width: 22, height: 4))

            // Tapered trunk
            let trunk = UIBezierPath()
            trunk.move(to: CGPoint(x: cx - 3.5, y: rect.height - 6))
            trunk.addQuadCurve(
                to: CGPoint(x: cx + lean - 2, y: rect.height * 0.30),
                controlPoint: CGPoint(x: cx - lean * 0.2 - 2, y: rect.height * 0.58)
            )
            trunk.addLine(to: CGPoint(x: cx + lean + 2, y: rect.height * 0.30))
            trunk.addQuadCurve(
                to: CGPoint(x: cx + 3.5, y: rect.height - 6),
                controlPoint: CGPoint(x: cx - lean * 0.2 + 2, y: rect.height * 0.58)
            )
            trunk.close()
            ctx.setFillColor(Ink.woodPale.cgColor)
            ctx.addPath(trunk.cgPath)
            ctx.fillPath()
            ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.35).cgColor)
            ctx.setLineWidth(1)
            ctx.addPath(trunk.cgPath)
            ctx.strokePath()

            // Ring marks
            ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.25).cgColor)
            ctx.setLineWidth(1)
            for i in 0..<4 {
                let t = 0.35 + CGFloat(i) * 0.12
                let y = rect.height * (1 - t * 0.7) - 4
                let x = cx + lean * t * 0.55
                ctx.move(to: CGPoint(x: x - 3, y: y))
                ctx.addLine(to: CGPoint(x: x + 3, y: y + 0.5))
                ctx.strokePath()
            }

            let top = CGPoint(x: cx + lean, y: rect.height * 0.28)
            // Broad arching fronds — fan out, then droop (classic palm read)
            let fronds: [(CGFloat, CGFloat, UIColor)] = [
                (-2.4, 22, Ink.grassDeep),
                (-1.7, 26, Ink.leaf),
                (-0.9, 28, Ink.leafLight),
                (-0.2, 24, Ink.leaf),
                (0.6, 27, Ink.leafLight),
                (1.3, 25, Ink.leaf),
                (2.0, 22, Ink.grassDeep),
                (2.6, 18, Ink.leaf),
            ]
            for (angle, len, color) in fronds {
                let tip = CGPoint(
                    x: top.x + cos(angle - .pi / 2) * len,
                    y: top.y + sin(angle - .pi / 2) * len * 0.55 + 10
                )
                let control = CGPoint(
                    x: top.x + cos(angle - .pi / 2) * len * 0.45,
                    y: top.y - 10 + abs(angle) * 2
                )
                // Frond body (filled wedge via thick stroke)
                ctx.setStrokeColor(color.cgColor)
                ctx.setLineWidth(3.2)
                ctx.setLineCap(.round)
                ctx.move(to: top)
                ctx.addQuadCurve(to: tip, control: control)
                ctx.strokePath()
                // Leaflet hint
                ctx.setStrokeColor(color.withAlphaComponent(0.7).cgColor)
                ctx.setLineWidth(1.2)
                ctx.move(to: CGPoint(x: (top.x + tip.x) * 0.5, y: (top.y + tip.y) * 0.5 - 2))
                ctx.addLine(to: tip)
                ctx.strokePath()
            }
            // Coconut cluster under the crown
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fillEllipse(in: CGRect(x: top.x - 4, y: top.y + 1, width: 5, height: 5))
            ctx.fillEllipse(in: CGRect(x: top.x + 1, y: top.y + 2, width: 4.5, height: 4.5))
        }
    }

    static func rockTexture(variant: Int) -> SKTexture {
        texture(key: "rock-v1-\(variant)", size: Scale.rock) { ctx, rect in
            ctx.setFillColor(Ink.shadow.cgColor)
            ctx.fillEllipse(in: CGRect(x: rect.midX - 12, y: rect.height - 5, width: 24, height: 4))
            let base = variant == 0
                ? CGRect(x: rect.midX - 14, y: rect.height - 18, width: 28, height: 14)
                : CGRect(x: rect.midX - 10, y: rect.height - 16, width: 22, height: 12)
            ctx.setFillColor(Ink.stone.cgColor)
            ctx.fillEllipse(in: base)
            ctx.setFillColor(Ink.stoneDeep.withAlphaComponent(0.45).cgColor)
            ctx.fillEllipse(in: base.insetBy(dx: 4, dy: 3).offsetBy(dx: 2, dy: 1))
            ctx.setFillColor(UIColor.white.withAlphaComponent(0.18).cgColor)
            ctx.fillEllipse(in: CGRect(x: base.minX + 4, y: base.minY + 2, width: 8, height: 4))
        }
    }

    static func debrisTexture(variant: Int) -> SKTexture {
        texture(key: "debris-v1-\(variant)", size: Scale.debris) { ctx, rect in
            ctx.setFillColor(Ink.shadow.cgColor)
            ctx.fillEllipse(in: CGRect(x: rect.midX - 9, y: rect.height - 4, width: 18, height: 3))
            if variant == 0 {
                ctx.saveGState()
                ctx.translateBy(x: rect.midX, y: rect.height - 10)
                ctx.rotate(by: 0.35)
                ctx.setFillColor(Ink.wood.cgColor)
                ctx.fill(CGRect(x: -12, y: -2, width: 24, height: 4))
                ctx.setFillColor(Ink.woodDeep.cgColor)
                ctx.fill(CGRect(x: -10, y: -1, width: 3, height: 2))
                ctx.restoreGState()
            } else {
                ctx.setFillColor(Ink.woodDeep.cgColor)
                ctx.fill(CGRect(x: rect.midX - 8, y: rect.height - 14, width: 5, height: 10))
                ctx.saveGState()
                ctx.translateBy(x: rect.midX + 4, y: rect.height - 10)
                ctx.rotate(by: -0.7)
                ctx.setFillColor(Ink.woodPale.cgColor)
                ctx.fill(CGRect(x: -8, y: -1.5, width: 16, height: 3))
                ctx.restoreGState()
                ctx.setFillColor(Ink.terracotta.withAlphaComponent(0.8).cgColor)
                ctx.fillEllipse(in: CGRect(x: rect.midX - 2, y: rect.height - 12, width: 5, height: 4))
            }
        }
    }

    static func brokenFenceTexture(variant: Int) -> SKTexture {
        texture(key: "fence-v1-\(variant)", size: Scale.fence) { ctx, rect in
            ctx.setFillColor(Ink.shadow.cgColor)
            ctx.fillEllipse(in: CGRect(x: 4, y: rect.height - 4, width: rect.width - 8, height: 3))
            let posts: [CGFloat] = variant == 0 ? [8, 20, 32] : [6, 18]
            for (i, x) in posts.enumerated() {
                let h: CGFloat = (i == 1 && variant == 0) ? 8 : 16
                let lean: CGFloat = (variant == 1 && i == 1) ? 0.35 : 0
                ctx.saveGState()
                ctx.translateBy(x: x, y: rect.height - 4)
                ctx.rotate(by: lean)
                ctx.setFillColor(Ink.woodDeep.cgColor)
                ctx.fill(CGRect(x: -1.5, y: -h, width: 3, height: h))
                ctx.restoreGState()
            }
            if variant == 0 {
                ctx.setStrokeColor(Ink.wood.cgColor)
                ctx.setLineWidth(2)
                ctx.move(to: CGPoint(x: 8, y: rect.height - 14))
                ctx.addLine(to: CGPoint(x: 20, y: rect.height - 13))
                ctx.strokePath()
                // Sagging / broken rail
                ctx.setStrokeColor(Ink.woodPale.cgColor)
                ctx.move(to: CGPoint(x: 20, y: rect.height - 12))
                ctx.addQuadCurve(
                    to: CGPoint(x: 34, y: rect.height - 8),
                    control: CGPoint(x: 28, y: rect.height - 6)
                )
                ctx.strokePath()
            }
        }
    }

    /// Soft isometric path diamond for the clearing.
    static func pathStoneTexture() -> SKTexture {
        let size = CGSize(width: 20, height: 12)
        return texture(key: AssetKey.env("path"), size: size) { ctx, rect in
            let p = UIBezierPath()
            p.move(to: CGPoint(x: rect.midX, y: 1))
            p.addLine(to: CGPoint(x: rect.maxX - 1, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - 1))
            p.addLine(to: CGPoint(x: 1, y: rect.midY))
            p.close()
            ctx.setFillColor(Ink.stone.withAlphaComponent(0.75).cgColor)
            ctx.addPath(p.cgPath)
            ctx.fillPath()
            ctx.setStrokeColor(Ink.stoneDeep.withAlphaComponent(0.35).cgColor)
            ctx.setLineWidth(0.8)
            ctx.addPath(p.cgPath)
            ctx.strokePath()
        }
    }

    // MARK: - Environmental props (reusable scene pieces)

    static func bushTexture(variant: Int = 0) -> SKTexture {
        texture(key: AssetKey.env("bush", variant: variant), size: Scale.bush) { ctx, rect in
            ctx.setFillColor(Ink.shadow.cgColor)
            ctx.fillEllipse(in: CGRect(x: 4, y: rect.height - 4, width: rect.width - 8, height: 3))
            let greens = [Ink.leaf, Ink.leafLight, Ink.grassDeep]
            for i in 0..<5 {
                let x = 4 + CGFloat(i) * 4.2 + CGFloat(variant % 2)
                let r: CGFloat = 6 + CGFloat((i + variant) % 3)
                ctx.setFillColor(greens[i % 3].cgColor)
                ctx.fillEllipse(in: CGRect(x: x, y: rect.height - 10 - r * 0.6, width: r, height: r * 0.85))
            }
        }
    }

    static func flowerTexture(variant: Int = 0) -> SKTexture {
        texture(key: AssetKey.env("flower", variant: variant), size: Scale.flower) { ctx, rect in
            ctx.setStrokeColor(Ink.leaf.cgColor)
            ctx.setLineWidth(1.2)
            ctx.move(to: CGPoint(x: rect.midX, y: rect.height - 2))
            ctx.addLine(to: CGPoint(x: rect.midX, y: rect.height * 0.45))
            ctx.strokePath()
            let petal = variant == 0 ? Ink.awning : Ink.awningAlt
            for i in 0..<5 {
                let a = CGFloat(i) / 5 * .pi * 2
                ctx.setFillColor(petal.cgColor)
                ctx.fillEllipse(in: CGRect(
                    x: rect.midX + cos(a) * 3 - 2,
                    y: rect.height * 0.35 + sin(a) * 3 - 2,
                    width: 4, height: 4
                ))
            }
            ctx.setFillColor(Ink.awningAlt.cgColor)
            ctx.fillEllipse(in: CGRect(x: rect.midX - 1.5, y: rect.height * 0.35 - 1.5, width: 3, height: 3))
        }
    }

    static func barrelTexture() -> SKTexture {
        texture(key: AssetKey.env("barrel"), size: Scale.barrel) { ctx, rect in
            paintContactShadow(ctx, in: rect)
            paintBarrel(ctx, at: rect.midX - 3, y: rect.height - 14, h: 12)
        }
    }

    static func cratePropTexture() -> SKTexture {
        texture(key: AssetKey.env("crate"), size: Scale.crate) { ctx, rect in
            paintContactShadow(ctx, in: rect)
            paintCrate(ctx, at: 4, y: rect.height - 12)
        }
    }

    static func lanternTexture(lit: Bool = true) -> SKTexture {
        texture(key: AssetKey.env("lantern", variant: lit ? 1 : 0), size: Scale.lantern) { ctx, rect in
            paintLantern(ctx, at: rect.midX - 2.5, y: 2, lit: lit)
        }
    }

    static func boatTexture(variant: Int = 0) -> SKTexture {
        texture(key: AssetKey.env("boat", variant: variant), size: Scale.boat) { ctx, rect in
            let y = rect.height * 0.55
            // Pointed wooden hull (reads as a boat, not an oval)
            let hull = UIBezierPath()
            hull.move(to: CGPoint(x: 3, y: y))
            hull.addQuadCurve(
                to: CGPoint(x: rect.width - 3, y: y),
                controlPoint: CGPoint(x: rect.midX, y: rect.height * 0.92)
            )
            hull.addLine(to: CGPoint(x: rect.width - 8, y: y - 5))
            hull.addQuadCurve(
                to: CGPoint(x: 8, y: y - 5),
                controlPoint: CGPoint(x: rect.midX, y: y - 9)
            )
            hull.close()
            ctx.setFillColor((variant == 0 ? Ink.wood : Ink.tealMuted).cgColor)
            ctx.addPath(hull.cgPath); ctx.fillPath()
            ctx.setStrokeColor(Ink.woodDeep.cgColor)
            ctx.setLineWidth(1)
            ctx.addPath(hull.cgPath); ctx.strokePath()
            // Gunwale
            ctx.setStrokeColor(Ink.woodPale.cgColor)
            ctx.setLineWidth(1.2)
            ctx.move(to: CGPoint(x: 9, y: y - 5))
            ctx.addQuadCurve(to: CGPoint(x: rect.width - 9, y: y - 5), control: CGPoint(x: rect.midX, y: y - 8))
            ctx.strokePath()
            // Mast + tiny sail
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: rect.midX - 0.8, y: 2, width: 1.6, height: y - 6))
            if variant == 0 {
                ctx.setFillColor(UIColor.white.withAlphaComponent(0.85).cgColor)
                let sail = UIBezierPath()
                sail.move(to: CGPoint(x: rect.midX, y: 3))
                sail.addLine(to: CGPoint(x: rect.midX + 10, y: y * 0.55))
                sail.addLine(to: CGPoint(x: rect.midX, y: y * 0.7))
                sail.close()
                ctx.addPath(sail.cgPath); ctx.fillPath()
            } else {
                ctx.setFillColor(Ink.awning.withAlphaComponent(0.9).cgColor)
                ctx.fill(CGRect(x: rect.midX - 7, y: 5, width: 9, height: 6))
            }
        }
    }

    static func benchTexture() -> SKTexture {
        texture(key: AssetKey.env("bench"), size: Scale.bench) { ctx, rect in
            paintContactShadow(ctx, in: rect)
            roundRect(ctx, CGRect(x: 2, y: rect.height - 8, width: rect.width - 4, height: 3.5), 1, Ink.woodPale, Ink.woodDeep)
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: 4, y: rect.height - 6, width: 2.5, height: 5))
            ctx.fill(CGRect(x: rect.width - 7, y: rect.height - 6, width: 2.5, height: 5))
        }
    }

    static func netTexture() -> SKTexture {
        texture(key: AssetKey.env("net"), size: Scale.net) { ctx, rect in
            ctx.setStrokeColor(Ink.tealMuted.cgColor)
            ctx.setLineWidth(0.9)
            for i in 0..<5 {
                ctx.move(to: CGPoint(x: 2, y: 4 + CGFloat(i) * 3))
                ctx.addLine(to: CGPoint(x: rect.width - 2, y: 6 + CGFloat(i) * 3))
                ctx.strokePath()
                ctx.move(to: CGPoint(x: 4 + CGFloat(i) * 4, y: 2))
                ctx.addLine(to: CGPoint(x: 2 + CGFloat(i) * 3, y: rect.height - 2))
                ctx.strokePath()
            }
        }
    }

    static func signTexture() -> SKTexture {
        texture(key: AssetKey.env("sign"), size: Scale.sign) { ctx, rect in
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: rect.midX - 1, y: rect.height - 14, width: 2, height: 12))
            roundRect(ctx, CGRect(x: 2, y: 2, width: rect.width - 4, height: 10), 1, Ink.woodPale, Ink.woodDeep)
            ctx.setFillColor(Ink.teal.cgColor)
            ctx.fill(CGRect(x: 4, y: 4, width: rect.width - 8, height: 2))
        }
    }

    static func driftwoodTexture(variant: Int = 0) -> SKTexture {
        texture(key: AssetKey.env("driftwood", variant: variant), size: Scale.debris) { ctx, rect in
            ctx.setFillColor(Ink.shadow.cgColor)
            ctx.fillEllipse(in: CGRect(x: 4, y: rect.height - 4, width: rect.width - 8, height: 3))
            ctx.saveGState()
            ctx.translateBy(x: rect.midX, y: rect.height - 10)
            ctx.rotate(by: variant == 0 ? 0.3 : -0.45)
            ctx.setFillColor(Ink.woodPale.cgColor)
            ctx.fill(CGRect(x: -12, y: -2, width: 24, height: 4))
            ctx.restoreGState()
        }
    }

    /// Intentionally empty — oval “contact shadows” read as loading rings under every prop.
    private static func paintContactShadow(_ ctx: CGContext, in rect: CGRect) {
        _ = (ctx, rect)
    }

    /// Kept for legacy helpers that still call the old name.
    private static func paintGroundPad(_ ctx: CGContext, in rect: CGRect) {
        paintContactShadow(ctx, in: rect)
    }

    private static func drawBuilding(kind: BuildingKind, level: Int, ctx: CGContext, rect: CGRect) {
        switch kind {
        case .campfire: drawCampfireHub(ctx, in: rect, level: level)
        case .shelter: drawFishermansHut(ctx, in: rect, level: level)
        case .lodge: drawFishingDock(ctx, in: rect, level: level)
        case .kitchen: drawLumberYard(ctx, in: rect, level: level)
        case .garden: drawCoastalFarm(ctx, in: rect, level: level)
        case .well: drawLighthouse(ctx, in: rect, level: level)
        case .workshop: drawTrainingGrounds(ctx, in: rect, level: level)
        case .cabin: drawResidentialCottages(ctx, in: rect, level: level)
        case .farm: drawTownHall(ctx, in: rect, level: level)
        case .cottage: drawResidentialCottages(ctx, in: rect, level: level)
        }
    }

    // MARK: Building helpers

    /// Gabled roof: front plane + darker side plane + clipped shingles + fascia.
    private static func paintGable(
        _ ctx: CGContext,
        left: CGFloat,
        wallTop: CGFloat,
        width: CGFloat,
        height: CGFloat,
        color: UIColor,
        overhang: CGFloat = 3
    ) {
        let tip = CGPoint(x: left + width * 0.5, y: wallTop - height)
        let bl = CGPoint(x: left - overhang, y: wallTop + 1)
        let br = CGPoint(x: left + width + overhang, y: wallTop + 1)
        let side = max(width * 0.12, 5)

        // Darker side plane (reads as 3D, not a flat sticker triangle)
        ctx.setFillColor(color.withAlphaComponent(0.55).cgColor)
        let sidePath = UIBezierPath()
        sidePath.move(to: tip)
        sidePath.addLine(to: br)
        sidePath.addLine(to: CGPoint(x: br.x - side, y: br.y))
        sidePath.addLine(to: CGPoint(x: tip.x + 1, y: tip.y + 2))
        sidePath.close()
        ctx.addPath(sidePath.cgPath)
        ctx.fillPath()

        // Front roof plane
        let front = UIBezierPath()
        front.move(to: tip)
        front.addLine(to: bl)
        front.addLine(to: CGPoint(x: br.x - side, y: br.y))
        front.close()
        ctx.setFillColor(color.cgColor)
        ctx.addPath(front.cgPath)
        ctx.fillPath()

        // Clipped shingle rows
        ctx.saveGState()
        ctx.addPath(front.cgPath)
        ctx.clip()
        ctx.setStrokeColor(UIColor.black.withAlphaComponent(0.14).cgColor)
        ctx.setLineWidth(0.7)
        let rows = max(Int(height / 3.2), 2)
        for i in 1..<rows {
            let t = CGFloat(i) / CGFloat(rows)
            let y = tip.y + t * (wallTop - tip.y)
            let half = (1 - t) * 0.5 * (width + overhang * 2) + t * (width * 0.5)
            ctx.move(to: CGPoint(x: tip.x - half + 1, y: y))
            ctx.addLine(to: CGPoint(x: tip.x + half - side * t - 1, y: y))
            ctx.strokePath()
        }
        ctx.restoreGState()

        // Ridge beam
        ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.7).cgColor)
        ctx.setLineWidth(1.6)
        ctx.setLineCap(.round)
        ctx.move(to: tip)
        ctx.addLine(to: CGPoint(x: tip.x + 1, y: tip.y + height * 0.35))
        ctx.strokePath()

        // Fascia / eave board
        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: bl.x, y: wallTop, width: br.x - bl.x - side * 0.3, height: 2.2))
    }

    /// Barn gambrel — two slopes per side, reads as farm instantly.
    private static func paintGambrel(
        _ ctx: CGContext,
        left: CGFloat,
        wallTop: CGFloat,
        width: CGFloat,
        height: CGFloat,
        color: UIColor
    ) {
        let midY = wallTop - height * 0.45
        let tip = CGPoint(x: left + width * 0.5, y: wallTop - height)
        let path = UIBezierPath()
        path.move(to: tip)
        path.addLine(to: CGPoint(x: left + width * 0.22, y: midY))
        path.addLine(to: CGPoint(x: left - 2, y: wallTop + 1))
        path.addLine(to: CGPoint(x: left + width + 2, y: wallTop + 1))
        path.addLine(to: CGPoint(x: left + width * 0.78, y: midY))
        path.close()
        ctx.setFillColor(color.cgColor)
        ctx.addPath(path.cgPath)
        ctx.fillPath()

        // Shade the right slope
        ctx.setFillColor(UIColor.black.withAlphaComponent(0.12).cgColor)
        let shade = UIBezierPath()
        shade.move(to: tip)
        shade.addLine(to: CGPoint(x: left + width * 0.78, y: midY))
        shade.addLine(to: CGPoint(x: left + width + 2, y: wallTop + 1))
        shade.addLine(to: CGPoint(x: left + width * 0.5, y: wallTop + 1))
        shade.close()
        ctx.addPath(shade.cgPath)
        ctx.fillPath()

        ctx.saveGState()
        ctx.addPath(path.cgPath)
        ctx.clip()
        ctx.setStrokeColor(UIColor.black.withAlphaComponent(0.15).cgColor)
        ctx.setLineWidth(0.7)
        for i in 1..<4 {
            let y = tip.y + CGFloat(i) * (height / 4.5)
            ctx.move(to: CGPoint(x: left + 2, y: y))
            ctx.addLine(to: CGPoint(x: left + width - 2, y: y))
            ctx.strokePath()
        }
        ctx.restoreGState()

        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: left - 2, y: wallTop, width: width + 4, height: 2))
    }

    /// Shed / lean-to — single slant, good for annexes & porch covers.
    private static func paintShed(
        _ ctx: CGContext,
        left: CGFloat,
        wallTop: CGFloat,
        width: CGFloat,
        tall: CGFloat,
        short: CGFloat,
        color: UIColor
    ) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: left - 1, y: wallTop - tall))
        path.addLine(to: CGPoint(x: left + width + 1, y: wallTop - short))
        path.addLine(to: CGPoint(x: left + width + 1, y: wallTop + 1))
        path.addLine(to: CGPoint(x: left - 1, y: wallTop + 1))
        path.close()
        ctx.setFillColor(color.cgColor)
        ctx.addPath(path.cgPath)
        ctx.fillPath()
        ctx.saveGState()
        ctx.addPath(path.cgPath)
        ctx.clip()
        ctx.setStrokeColor(UIColor.black.withAlphaComponent(0.12).cgColor)
        ctx.setLineWidth(0.6)
        for i in 1..<3 {
            let t = CGFloat(i) / 3
            let yL = wallTop - tall + t * (tall + 1)
            let yR = wallTop - short + t * (short + 1)
            ctx.move(to: CGPoint(x: left, y: yL))
            ctx.addLine(to: CGPoint(x: left + width, y: yR))
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    /// Flat canopy with slight pitch — gym / pavilion.
    private static func paintCanopy(
        _ ctx: CGContext,
        left: CGFloat,
        top: CGFloat,
        width: CGFloat,
        depth: CGFloat,
        color: UIColor
    ) {
        // Top deck
        let deck = UIBezierPath()
        deck.move(to: CGPoint(x: left + 3, y: top))
        deck.addLine(to: CGPoint(x: left + width - 1, y: top + 2))
        deck.addLine(to: CGPoint(x: left + width + 2, y: top + depth))
        deck.addLine(to: CGPoint(x: left - 2, y: top + depth - 2))
        deck.close()
        ctx.setFillColor(color.cgColor)
        ctx.addPath(deck.cgPath)
        ctx.fillPath()
        // Front lip
        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: left - 2, y: top + depth - 2, width: width + 4, height: 2.4))
        // Plank seams clipped
        ctx.saveGState()
        ctx.addPath(deck.cgPath)
        ctx.clip()
        ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.25).cgColor)
        ctx.setLineWidth(0.6)
        for i in 1..<5 {
            let x = left + CGFloat(i) * (width / 5)
            ctx.move(to: CGPoint(x: x, y: top + 1))
            ctx.addLine(to: CGPoint(x: x + 1, y: top + depth - 1))
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    /// Hip roof — truncated peak (lodge / cottage).
    private static func paintHip(
        _ ctx: CGContext,
        left: CGFloat,
        wallTop: CGFloat,
        width: CGFloat,
        height: CGFloat,
        color: UIColor
    ) {
        let peakW = width * 0.28
        let tipY = wallTop - height
        let path = UIBezierPath()
        path.move(to: CGPoint(x: left + width * 0.5 - peakW * 0.5, y: tipY))
        path.addLine(to: CGPoint(x: left + width * 0.5 + peakW * 0.5, y: tipY))
        path.addLine(to: CGPoint(x: left + width + 3, y: wallTop + 1))
        path.addLine(to: CGPoint(x: left - 3, y: wallTop + 1))
        path.close()
        ctx.setFillColor(color.cgColor)
        ctx.addPath(path.cgPath)
        ctx.fillPath()
        // Right hip shade
        ctx.setFillColor(UIColor.black.withAlphaComponent(0.14).cgColor)
        let shade = UIBezierPath()
        shade.move(to: CGPoint(x: left + width * 0.5 + peakW * 0.5, y: tipY))
        shade.addLine(to: CGPoint(x: left + width + 3, y: wallTop + 1))
        shade.addLine(to: CGPoint(x: left + width * 0.55, y: wallTop + 1))
        shade.close()
        ctx.addPath(shade.cgPath)
        ctx.fillPath()
        // Ridge board
        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: left + width * 0.5 - peakW * 0.5, y: tipY - 1, width: peakW, height: 2.2))
        ctx.saveGState()
        ctx.addPath(path.cgPath)
        ctx.clip()
        ctx.setStrokeColor(UIColor.black.withAlphaComponent(0.12).cgColor)
        ctx.setLineWidth(0.6)
        for i in 1..<3 {
            let y = tipY + CGFloat(i) * (height / 3.2)
            ctx.move(to: CGPoint(x: left + 2, y: y))
            ctx.addLine(to: CGPoint(x: left + width - 2, y: y))
            ctx.strokePath()
        }
        ctx.restoreGState()
        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: left - 3, y: wallTop, width: width + 6, height: 2))
    }

    /// Legacy alias used by drawHouse.
    private static func paintRoof(_ ctx: CGContext, left: CGFloat, wallTop: CGFloat, width: CGFloat, height: CGFloat, color: UIColor, ridge: UIColor? = nil) {
        paintGable(ctx, left: left, wallTop: wallTop, width: width, height: height, color: color)
        _ = ridge
    }

    private static func paintWindow(_ ctx: CGContext, _ r: CGRect, warm: Bool = true) {
        let glass = warm
            ? UIColor(red: 0.95, green: 0.88, blue: 0.55, alpha: 1)
            : UIColor(red: 0.72, green: 0.86, blue: 0.94, alpha: 1)
        // Frame first so mullions stay inside
        roundRect(ctx, r.insetBy(dx: -1, dy: -1), 1.4, Ink.woodDeep, nil)
        roundRect(ctx, r, 1.0, glass, nil)
        ctx.saveGState()
        ctx.addPath(UIBezierPath(roundedRect: r, cornerRadius: 1).cgPath)
        ctx.clip()
        ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.65).cgColor)
        ctx.setLineWidth(0.7)
        ctx.move(to: CGPoint(x: r.midX, y: r.minY))
        ctx.addLine(to: CGPoint(x: r.midX, y: r.maxY))
        ctx.move(to: CGPoint(x: r.minX, y: r.midY))
        ctx.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        ctx.strokePath()
        ctx.setFillColor(UIColor.white.withAlphaComponent(0.28).cgColor)
        ctx.fill(CGRect(x: r.minX + 1, y: r.minY + 1, width: r.width * 0.35, height: r.height * 0.35))
        ctx.restoreGState()
        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: r.minX - 1.2, y: r.maxY, width: r.width + 2.4, height: 1.4))
    }

    private static func paintDoor(_ ctx: CGContext, _ r: CGRect) {
        roundRect(ctx, r, 1.5, Ink.woodDeep, nil)
        ctx.saveGState()
        ctx.addPath(UIBezierPath(roundedRect: r, cornerRadius: 1.5).cgPath)
        ctx.clip()
        ctx.setStrokeColor(Ink.woodPale.withAlphaComponent(0.28).cgColor)
        ctx.setLineWidth(0.7)
        for i in 1..<3 {
            let x = r.minX + r.width * CGFloat(i) / 3
            ctx.move(to: CGPoint(x: x, y: r.minY + 1))
            ctx.addLine(to: CGPoint(x: x, y: r.maxY - 1))
            ctx.strokePath()
        }
        // Cross brace
        ctx.setStrokeColor(Ink.woodPale.withAlphaComponent(0.18).cgColor)
        ctx.move(to: CGPoint(x: r.minX + 1.5, y: r.minY + 2))
        ctx.addLine(to: CGPoint(x: r.maxX - 1.5, y: r.maxY - 2))
        ctx.strokePath()
        ctx.restoreGState()
        let knobR: CGFloat = min(2.2, r.width * 0.22)
        ctx.setFillColor(Ink.rope.cgColor)
        ctx.fillEllipse(in: CGRect(x: r.maxX - knobR - 1.5, y: r.midY - knobR * 0.5, width: knobR, height: knobR))
    }

    private static func paintChimney(_ ctx: CGContext, x: CGFloat, wallTop: CGFloat, tall: CGFloat = 14) {
        let body = CGRect(x: x, y: wallTop - tall, width: 6.5, height: tall + 1.5)
        roundRect(ctx, body, 1, Ink.stoneDeep, nil)
        fillStoneSpeckles(ctx, in: body)
        // Cap
        ctx.setFillColor(Ink.stone.cgColor)
        ctx.fill(CGRect(x: x - 1.5, y: wallTop - tall - 2, width: 9.5, height: 3))
        ctx.setFillColor(UIColor.white.withAlphaComponent(0.2).cgColor)
        ctx.fillEllipse(in: CGRect(x: x - 0.5, y: wallTop - tall - 8, width: 5, height: 4))
        ctx.fillEllipse(in: CGRect(x: x + 2, y: wallTop - tall - 12, width: 4, height: 3.5))
    }

    private static func paintSteps(_ ctx: CGContext, midX: CGFloat, baseY: CGFloat, width: CGFloat = 16) {
        ctx.setFillColor(Ink.dirtDeep.cgColor)
        ctx.fill(CGRect(x: midX - width / 2, y: baseY, width: width, height: 2.8))
        ctx.setFillColor(Ink.dirt.cgColor)
        ctx.fill(CGRect(x: midX - width / 2 + 1.5, y: baseY - 2.2, width: width - 3, height: 2.2))
    }

    private static func paintTimberFrame(_ ctx: CGContext, _ wall: CGRect) {
        ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.55).cgColor)
        ctx.setLineWidth(1.5)
        ctx.setLineJoin(.miter)
        let inset = wall.insetBy(dx: 1.5, dy: 1.5)
        ctx.stroke(inset)
        // Mid post — stop before door band
        ctx.move(to: CGPoint(x: wall.midX, y: inset.minY))
        ctx.addLine(to: CGPoint(x: wall.midX, y: inset.minY + inset.height * 0.28))
        ctx.strokePath()
        // Plate beam
        ctx.setFillColor(Ink.woodDeep.withAlphaComponent(0.35).cgColor)
        ctx.fill(CGRect(x: inset.minX, y: inset.minY, width: inset.width, height: 2.2))
    }

    private static func tipSafe(_ rect: CGRect, _ x: CGFloat) -> CGFloat {
        min(max(x, 4), rect.width - 4)
    }

    // MARK: Coastal settlement buildings (Prompt 3 — readable at mobile zoom)

    /// Shared prop: wooden barrel.
    private static func paintBarrel(_ ctx: CGContext, at x: CGFloat, y: CGFloat, h: CGFloat = 7) {
        roundRect(ctx, CGRect(x: x, y: y, width: 6, height: h), 1.5, Ink.wood, Ink.woodDeep)
        ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.5).cgColor)
        ctx.setLineWidth(0.8)
        ctx.move(to: CGPoint(x: x + 1, y: y + h * 0.35))
        ctx.addLine(to: CGPoint(x: x + 5, y: y + h * 0.35))
        ctx.move(to: CGPoint(x: x + 1, y: y + h * 0.65))
        ctx.addLine(to: CGPoint(x: x + 5, y: y + h * 0.65))
        ctx.strokePath()
    }

    private static func paintCrate(_ ctx: CGContext, at x: CGFloat, y: CGFloat) {
        roundRect(ctx, CGRect(x: x, y: y, width: 8, height: 6), 1, Ink.woodPale, Ink.woodDeep)
        ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.4).cgColor)
        ctx.setLineWidth(0.7)
        ctx.move(to: CGPoint(x: x + 4, y: y + 1))
        ctx.addLine(to: CGPoint(x: x + 4, y: y + 5))
        ctx.strokePath()
    }

    private static func paintLantern(_ ctx: CGContext, at x: CGFloat, y: CGFloat, lit: Bool) {
        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: x + 1.5, y: y + 6, width: 2, height: 6))
        roundRect(ctx, CGRect(x: x, y: y, width: 5, height: 7), 1, Ink.tealMuted, Ink.woodDeep)
        if lit {
            ctx.setFillColor(UIColor(red: 1, green: 0.85, blue: 0.4, alpha: 0.9).cgColor)
            ctx.fillEllipse(in: CGRect(x: x + 1, y: y + 1.5, width: 3, height: 3.5))
        }
    }

    /// Central Campfire — L1 spark ring, L2+ community hearth with seating / lanterns.
    private static func drawCampfireHub(_ ctx: CGContext, in rect: CGRect, level: Int) {
        let cx = rect.midX
        let baseY = rect.height - 10
        // Packed sand under the ring — flat, not a dark platter
        ctx.setFillColor(Ink.dirtLight.withAlphaComponent(0.5).cgColor)
        ctx.fill(CGRect(x: cx - 16, y: baseY + 1, width: 32, height: 3))
        // Stone ring (isometric-ish oval)
        for i in 0..<10 {
            let a = CGFloat(i) / 10 * .pi * 2 - 0.2
            let sx = cx + cos(a) * 16
            let sy = baseY + sin(a) * 5.5
            ctx.setFillColor((i % 2 == 0 ? Ink.stoneLite : Ink.stoneDeep).cgColor)
            ctx.fillEllipse(in: CGRect(x: sx - 4, y: sy - 3, width: 8, height: 5.5))
        }
        // Crossed logs
        ctx.saveGState(); ctx.translateBy(x: cx, y: baseY - 7); ctx.rotate(by: 0.4)
        ctx.setFillColor(Ink.woodDeep.cgColor); ctx.fill(CGRect(x: -13, y: -2, width: 26, height: 4)); ctx.restoreGState()
        ctx.saveGState(); ctx.translateBy(x: cx, y: baseY - 8); ctx.rotate(by: -0.55)
        ctx.setFillColor(Ink.wood.cgColor); ctx.fill(CGRect(x: -12, y: -2, width: 24, height: 3.5)); ctx.restoreGState()
        // Flame bowl (static — animated flame layered in CampScene when lit)
        ctx.setFillColor(UIColor(red: 1, green: 0.45, blue: 0.12, alpha: 0.95).cgColor)
        ctx.fillEllipse(in: CGRect(x: cx - 7, y: baseY - 18, width: 14, height: 12))
        ctx.setFillColor(UIColor(red: 1, green: 0.85, blue: 0.35, alpha: 0.95).cgColor)
        ctx.fillEllipse(in: CGRect(x: cx - 4, y: baseY - 22, width: 8, height: 10))
        ctx.setFillColor(UIColor(red: 1, green: 0.95, blue: 0.7, alpha: 0.85).cgColor)
        ctx.fillEllipse(in: CGRect(x: cx - 2, y: baseY - 26, width: 4, height: 6))
        if level >= 2 {
            // Log seating
            for (dx, rot) in [(-22.0, 0.15), (18.0, -0.2)] as [(CGFloat, CGFloat)] {
                ctx.saveGState(); ctx.translateBy(x: cx + dx, y: baseY - 2); ctx.rotate(by: rot)
                roundRect(ctx, CGRect(x: -10, y: -3, width: 20, height: 5), 1.5, Ink.woodPale, Ink.woodDeep)
                ctx.restoreGState()
            }
            paintLantern(ctx, at: cx - 26, y: baseY - 18, lit: true)
            paintLantern(ctx, at: cx + 20, y: baseY - 18, lit: true)
        }
        if level >= 3 {
            // Activity ring — more seating + drum
            roundRect(ctx, CGRect(x: cx - 4, y: baseY - 6, width: 8, height: 5), 1, Ink.terracotta, Ink.terracottaDeep)
        }
    }

    /// Fisherman's Hut — weathered timber + terracotta + nets.
    private static func drawFishermansHut(_ ctx: CGContext, in rect: CGRect, level: Int) {
        let w: CGFloat = level >= 3 ? 44 : 40
        let h: CGFloat = 22
        let left = rect.midX - w / 2
        let top = rect.height - 14 - h
        let wall = CGRect(x: left, y: top, width: w, height: h)
        // Stilts / deck
        ctx.setFillColor(Ink.wood.cgColor)
        ctx.fill(CGRect(x: left + 2, y: rect.height - 12, width: w - 4, height: 3))
        for x in [left + 6, left + w - 10] as [CGFloat] {
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: x, y: rect.height - 12, width: 2.5, height: 5))
        }
        roundRect(ctx, wall, 2, Ink.woodPale, Ink.woodDeep)
        fillWoodGrain(ctx, in: wall, pale: Ink.woodPale, mid: Ink.wood, deep: Ink.woodDeep, seed: 11)
        paintGable(ctx, left: left, wallTop: top, width: w, height: 13, color: Ink.terracotta, overhang: 3)
        paintDoor(ctx, CGRect(x: rect.midX - 5, y: top + 6, width: 10, height: h - 6))
        paintWindow(ctx, CGRect(x: left + 5, y: top + 5, width: 7, height: 6))
        // Net drape
        ctx.setStrokeColor(Ink.tealMuted.cgColor)
        ctx.setLineWidth(0.9)
        for i in 0..<4 {
            let x0 = left + w - 2
            ctx.move(to: CGPoint(x: x0, y: top + 4 + CGFloat(i)))
            ctx.addLine(to: CGPoint(x: x0 + 8, y: top + 14 + CGFloat(i) * 2))
            ctx.strokePath()
        }
        paintBarrel(ctx, at: left + w - 4, y: rect.height - 16)
        if level >= 2 {
            paintCrate(ctx, at: left - 2, y: rect.height - 15)
        }
    }

    /// Fishing Dock — pier head, boat, nets, barrels (plot icon; full pier drawn in CampScene).
    private static func drawFishingDock(_ ctx: CGContext, in rect: CGRect, level: Int) {
        let cx = rect.midX
        // Pier planks isometric diamond
        let deck = UIBezierPath()
        deck.move(to: CGPoint(x: cx, y: rect.height - 28))
        deck.addLine(to: CGPoint(x: cx + 26, y: rect.height - 18))
        deck.addLine(to: CGPoint(x: cx, y: rect.height - 10))
        deck.addLine(to: CGPoint(x: cx - 26, y: rect.height - 18))
        deck.close()
        ctx.setFillColor(Ink.wood.cgColor)
        ctx.addPath(deck.cgPath); ctx.fillPath()
        ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.35).cgColor)
        ctx.setLineWidth(0.8)
        for i in 0..<5 {
            let t = CGFloat(i) / 5
            ctx.move(to: CGPoint(x: cx - 20 + t * 8, y: rect.height - 18 - t * 4))
            ctx.addLine(to: CGPoint(x: cx + 8 - t * 6, y: rect.height - 14 + t * 2))
            ctx.strokePath()
        }
        // Pilings
        for dx in [-18.0, -6.0, 8.0, 18.0] as [CGFloat] {
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: cx + dx, y: rect.height - 14, width: 3, height: 8))
        }
        // Tied boat
        ctx.setFillColor(Ink.teal.cgColor)
        ctx.fillEllipse(in: CGRect(x: cx + 10, y: rect.height - 22, width: 22, height: 8))
        ctx.setFillColor(Ink.woodPale.cgColor)
        ctx.fill(CGRect(x: cx + 18, y: rect.height - 26, width: 2, height: 6))
        // Net pile + barrels
        ctx.setStrokeColor(Ink.rope.cgColor)
        ctx.setLineWidth(1.2)
        ctx.strokeEllipse(in: CGRect(x: cx - 22, y: rect.height - 24, width: 12, height: 8))
        paintBarrel(ctx, at: cx - 8, y: rect.height - 18)
        if level >= 2 { paintCrate(ctx, at: cx + 2, y: rect.height - 17) }
        if level >= 3 {
            // Extra berth post
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: cx + 24, y: rect.height - 30, width: 3, height: 14))
        }
    }

    /// Lumber Yard — open shed with posts under the roof, round logs with bark ends, chips.
    private static func drawLumberYard(_ ctx: CGContext, in rect: CGRect, level: Int) {
        let groundY = rect.height - 8
        // Packed sawdust / dirt under the shed (flat, not a ring)
        ctx.setFillColor(Ink.dirt.withAlphaComponent(0.55).cgColor)
        ctx.fill(CGRect(x: 10, y: groundY - 2, width: 52, height: 5))
        ctx.setFillColor(Ink.dirtLight.withAlphaComponent(0.35).cgColor)
        for i in 0..<6 {
            ctx.fillEllipse(in: CGRect(x: 14 + CGFloat(i) * 7, y: groundY - 1, width: 3, height: 1.6))
        }

        let postLeft: CGFloat = rect.midX - 14
        let postRight: CGFloat = rect.midX + 12
        let beamY = rect.height - 34
        let postH = groundY - beamY

        // Four posts — tops meet the beam (no gap under roof)
        for x in [postLeft, postRight] as [CGFloat] {
            roundRect(ctx, CGRect(x: x, y: beamY, width: 3.2, height: postH), 0.8, Ink.woodDeep, nil)
            // Foot block
            roundRect(ctx, CGRect(x: x - 1, y: groundY - 2, width: 5.2, height: 2.5), 0.6, Ink.wood, Ink.woodDeep)
        }
        // Ridge / crossbeam sitting on posts
        roundRect(ctx, CGRect(x: postLeft - 2, y: beamY - 1.5, width: postRight - postLeft + 7, height: 3.2), 0.8, Ink.woodPale, Ink.woodDeep)
        // Roof plane rests on the beam
        paintShed(ctx, left: postLeft - 4, wallTop: beamY - 1, width: 36, tall: 9, short: 4, color: Ink.terracotta)

        // Round log pile — bark cylinders + lighter cut ends (reads as felled timber)
        let logRows = level >= 2 ? 3 : 2
        for row in 0..<logRows {
            for i in 0..<3 {
                let lx = 7 + CGFloat(i) * 9
                let ly = groundY - 6 - CGFloat(row) * 5
                // Log body
                roundRect(ctx, CGRect(x: lx, y: ly, width: 14, height: 4.2), 2, row % 2 == 0 ? Ink.wood : Ink.woodDeep, nil)
                // Bark rings
                ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.45).cgColor)
                ctx.setLineWidth(0.6)
                ctx.stroke(CGRect(x: lx + 3, y: ly, width: 0.01, height: 4.2))
                ctx.stroke(CGRect(x: lx + 8, y: ly, width: 0.01, height: 4.2))
                // Cut end (lighter disk)
                ctx.setFillColor(Ink.woodPale.cgColor)
                ctx.fillEllipse(in: CGRect(x: lx + 11.5, y: ly - 0.2, width: 4.2, height: 4.6))
                ctx.setStrokeColor(Ink.woodDeep.cgColor)
                ctx.setLineWidth(0.7)
                ctx.strokeEllipse(in: CGRect(x: lx + 11.5, y: ly - 0.2, width: 4.2, height: 4.6))
                ctx.setStrokeColor(Ink.dirtDeep.withAlphaComponent(0.5).cgColor)
                ctx.strokeEllipse(in: CGRect(x: lx + 12.5, y: ly + 0.8, width: 2.2, height: 2.4))
            }
        }

        // Workbench + axe
        roundRect(ctx, CGRect(x: rect.midX + 6, y: groundY - 6, width: 18, height: 4), 1, Ink.woodPale, Ink.woodDeep)
        roundRect(ctx, CGRect(x: rect.midX + 8, y: groundY - 4, width: 2.5, height: 4), 0.5, Ink.woodDeep, nil)
        roundRect(ctx, CGRect(x: rect.midX + 20, y: groundY - 4, width: 2.5, height: 4), 0.5, Ink.woodDeep, nil)
        // Axe head on bench
        ctx.setFillColor(Ink.stoneLite.cgColor)
        ctx.fill(CGRect(x: rect.midX + 12, y: groundY - 10, width: 7, height: 3.5))
        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: rect.midX + 14.5, y: groundY - 14, width: 2, height: 6))

        if level >= 3 {
            // Standing trunk waiting to be split
            roundRect(ctx, CGRect(x: 52, y: groundY - 16, width: 5, height: 14), 1.5, Ink.wood, Ink.woodDeep)
            ctx.setFillColor(Ink.woodPale.cgColor)
            ctx.fillEllipse(in: CGRect(x: 51.5, y: groundY - 18, width: 6, height: 4))
        }
    }

    /// Farm — crop rows, barn, fences; windmill at L3+.
    private static func drawCoastalFarm(_ ctx: CGContext, in rect: CGRect, level: Int) {
        // Crop rows
        for i in 0..<4 {
            let y = rect.height - 14 - CGFloat(i) * 3.2
            ctx.setFillColor(Ink.dirt.cgColor)
            ctx.fill(CGRect(x: 6, y: y, width: 28, height: 2.4))
            ctx.setFillColor((i % 2 == 0 ? Ink.leaf : Ink.leafLight).cgColor)
            for j in 0..<5 {
                ctx.fillEllipse(in: CGRect(x: 8 + CGFloat(j) * 5, y: y - 2.5, width: 3, height: 3))
            }
        }
        // Small barn
        let left = rect.midX + 2
        let top = rect.height - 34
        let wall = CGRect(x: left, y: top, width: 26, height: 18)
        roundRect(ctx, wall, 2, Ink.canvasShade, Ink.woodDeep)
        paintGable(ctx, left: left, wallTop: top, width: 26, height: 10, color: Ink.terracotta, overhang: 2)
        paintDoor(ctx, CGRect(x: left + 8, y: top + 6, width: 10, height: 12))
        paintBarrel(ctx, at: left - 6, y: rect.height - 16)
        // Fence stub
        for x in [6.0, 14.0, 22.0] as [CGFloat] {
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: x, y: rect.height - 20, width: 2, height: 8))
        }
        ctx.setStrokeColor(Ink.wood.cgColor)
        ctx.setLineWidth(1.2)
        ctx.move(to: CGPoint(x: 6, y: rect.height - 16)); ctx.addLine(to: CGPoint(x: 24, y: rect.height - 16)); ctx.strokePath()
        if level >= 3 {
            // Windmill
            let mx = left + 30
            let my = top - 2
            ctx.setFillColor(Ink.stoneLite.cgColor)
            ctx.fill(CGRect(x: mx, y: my, width: 6, height: 18))
            ctx.setStrokeColor(Ink.woodPale.cgColor)
            ctx.setLineWidth(2)
            for a in [0.0, .pi / 2, .pi, .pi * 1.5] as [CGFloat] {
                ctx.move(to: CGPoint(x: mx + 3, y: my))
                ctx.addLine(to: CGPoint(x: mx + 3 + cos(a) * 10, y: my + sin(a) * 10))
                ctx.strokePath()
            }
        }
    }

    /// Lighthouse — white tower, terracotta lantern room, glow.
    private static func drawLighthouse(_ ctx: CGContext, in rect: CGRect, level: Int) {
        let cx = rect.midX
        let baseY = rect.height - 10
        // Rock base
        ctx.setFillColor(Ink.stoneDeep.cgColor)
        ctx.fillEllipse(in: CGRect(x: cx - 16, y: baseY - 2, width: 32, height: 8))
        // Tapered tower
        let tower = UIBezierPath()
        tower.move(to: CGPoint(x: cx - 10, y: baseY - 2))
        tower.addLine(to: CGPoint(x: cx - 7, y: baseY - 42))
        tower.addLine(to: CGPoint(x: cx + 7, y: baseY - 42))
        tower.addLine(to: CGPoint(x: cx + 10, y: baseY - 2))
        tower.close()
        ctx.setFillColor(Ink.canvas.cgColor)
        ctx.addPath(tower.cgPath); ctx.fillPath()
        ctx.setStrokeColor(Ink.stoneDeep.withAlphaComponent(0.35).cgColor)
        ctx.setLineWidth(1)
        ctx.addPath(tower.cgPath); ctx.strokePath()
        // Red band
        ctx.setFillColor(Ink.terracotta.cgColor)
        ctx.fill(CGRect(x: cx - 8.5, y: baseY - 22, width: 17, height: 5))
        // Lantern room
        roundRect(ctx, CGRect(x: cx - 8, y: baseY - 50, width: 16, height: 10), 1.5, Ink.canvasShade, Ink.woodDeep)
        paintGable(ctx, left: cx - 10, wallTop: baseY - 50, width: 20, height: 8, color: Ink.terracottaDeep, overhang: 2)
        // Glow
        ctx.setFillColor(UIColor(red: 1, green: 0.9, blue: 0.5, alpha: level >= 2 ? 0.55 : 0.25).cgColor)
        ctx.fillEllipse(in: CGRect(x: cx - 6, y: baseY - 48, width: 12, height: 8))
        paintDoor(ctx, CGRect(x: cx - 4, y: baseY - 14, width: 8, height: 10))
        if level >= 3 {
            ctx.setStrokeColor(Ink.woodDeep.cgColor)
            ctx.setLineWidth(1.2)
            ctx.strokeEllipse(in: CGRect(x: cx - 12, y: baseY - 40, width: 24, height: 4))
        }
    }

    /// Training Grounds — coastal fitness yard (not a commercial gym).
    private static func drawTrainingGrounds(_ ctx: CGContext, in rect: CGRect, level: Int) {
        // Flat packed sand/stone pad — not a dark ring under the frame
        ctx.setFillColor(Ink.stone.withAlphaComponent(0.55).cgColor)
        ctx.fill(CGRect(x: 12, y: rect.height - 12, width: 48, height: 5))
        fillStoneSpeckles(ctx, in: CGRect(x: 14, y: rect.height - 11, width: 44, height: 4))
        // Pull-up frame
        let left = rect.midX - 18
        let top = rect.height - 40
        for x in [left, left + 32] as [CGFloat] {
            roundRect(ctx, CGRect(x: x, y: top, width: 3.5, height: 24), 1, Ink.woodDeep, nil)
        }
        ctx.setFillColor(Ink.stoneDeep.cgColor)
        ctx.fill(CGRect(x: left, y: top + 4, width: 35, height: 2.5))
        // Bench + barbell
        roundRect(ctx, CGRect(x: left + 6, y: rect.height - 20, width: 20, height: 3), 1, Ink.woodPale, Ink.woodDeep)
        ctx.setStrokeColor(Ink.stoneDeep.cgColor)
        ctx.setLineWidth(1.6)
        ctx.move(to: CGPoint(x: left + 4, y: rect.height - 24))
        ctx.addLine(to: CGPoint(x: left + 28, y: rect.height - 24))
        ctx.strokePath()
        ctx.setFillColor(Ink.stoneDeep.cgColor)
        ctx.fillEllipse(in: CGRect(x: left + 2, y: rect.height - 27, width: 6, height: 6))
        ctx.fillEllipse(in: CGRect(x: left + 26, y: rect.height - 27, width: 6, height: 6))
        // Banner
        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: left + 34, y: top, width: 2.5, height: 20))
        ctx.setFillColor(Ink.teal.cgColor)
        ctx.fill(CGRect(x: left + 36, y: top + 2, width: 10, height: 7))
        if level >= 2 {
            // Weight rack
            for i in 0..<3 {
                ctx.setFillColor(Ink.stoneDeep.cgColor)
                ctx.fillEllipse(in: CGRect(x: 10 + CGFloat(i) * 5, y: rect.height - 22, width: 4, height: 4))
            }
        }
        if level >= 3 {
            paintCanopy(ctx, left: left - 2, top: top - 2, width: 40, depth: 5, color: Ink.canvas)
        }
    }

    /// Residential — L1 tent, L2 timber shelter, L3+ whitewash cottage.
    private static func drawResidentialCottages(_ ctx: CGContext, in rect: CGRect, level: Int) {
        if level <= 1 {
            // Tent
            let tip = CGPoint(x: rect.midX, y: rect.height - 42)
            let tent = UIBezierPath()
            tent.move(to: tip)
            tent.addLine(to: CGPoint(x: rect.midX + 22, y: rect.height - 12))
            tent.addLine(to: CGPoint(x: rect.midX - 22, y: rect.height - 12))
            tent.close()
            ctx.setFillColor(Ink.canvas.cgColor)
            ctx.addPath(tent.cgPath); ctx.fillPath()
            ctx.setFillColor(Ink.canvasShade.cgColor)
            let side = UIBezierPath()
            side.move(to: tip)
            side.addLine(to: CGPoint(x: rect.midX + 22, y: rect.height - 12))
            side.addLine(to: CGPoint(x: rect.midX + 8, y: rect.height - 12))
            side.close()
            ctx.addPath(side.cgPath); ctx.fillPath()
            ctx.setStrokeColor(Ink.woodDeep.cgColor)
            ctx.setLineWidth(1.2)
            ctx.move(to: tip); ctx.addLine(to: CGPoint(x: rect.midX, y: rect.height - 12)); ctx.strokePath()
            return
        }
        if level == 2 {
            // Timber shelter
            let left = rect.midX - 18
            let top = rect.height - 32
            roundRect(ctx, CGRect(x: left, y: top, width: 36, height: 18), 2, Ink.woodPale, Ink.woodDeep)
            paintShed(ctx, left: left, wallTop: top, width: 36, tall: 10, short: 5, color: Ink.woodDeep)
            paintDoor(ctx, CGRect(x: rect.midX - 4, y: top + 5, width: 8, height: 13))
            return
        }
        // Established whitewash cottage
        let w: CGFloat = 40
        let h: CGFloat = 20
        let left = rect.midX - w / 2
        let top = rect.height - 12 - h
        roundRect(ctx, CGRect(x: left, y: top, width: w, height: h), 2, Ink.canvas, Ink.stoneDeep)
        paintGable(ctx, left: left, wallTop: top, width: w, height: 12, color: Ink.terracotta, overhang: 3)
        paintDoor(ctx, CGRect(x: rect.midX - 4.5, y: top + 5, width: 9, height: h - 5))
        paintWindow(ctx, CGRect(x: left + 5, y: top + 5, width: 7, height: 6))
        paintChimney(ctx, x: left + w - 10, wallTop: top, tall: 10)
        // Flower box
        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: left + 4, y: top + 11, width: 9, height: 2))
        ctx.setFillColor(Ink.awning.cgColor)
        ctx.fillEllipse(in: CGRect(x: left + 5, y: top + 8, width: 3, height: 3))
        ctx.setFillColor(Ink.awningAlt.cgColor)
        ctx.fillEllipse(in: CGRect(x: left + 9, y: top + 8, width: 3, height: 3))
        if level >= 4 {
            // Neighbor cottage peek
            roundRect(ctx, CGRect(x: left + w - 4, y: top + 4, width: 14, height: 14), 1.5, Ink.canvasShade, Ink.stoneDeep)
            paintGable(ctx, left: left + w - 5, wallTop: top + 4, width: 16, height: 8, color: Ink.terracottaDeep, overhang: 1)
        }
    }

    /// Town Hall — larger stone landmark; market stalls tuck against the stairs.
    private static func drawTownHall(_ ctx: CGContext, in rect: CGRect, level: Int) {
        let w: CGFloat = 50
        let h: CGFloat = 28
        let left = rect.midX - w / 2
        let top = rect.height - 14 - h
        // Stairs
        for i in 0..<3 {
            let sw = w - CGFloat(i) * 6
            ctx.setFillColor(Ink.stoneLite.cgColor)
            ctx.fill(CGRect(x: rect.midX - sw / 2, y: rect.height - 12 + CGFloat(i) * 2, width: sw, height: 2.5))
        }
        roundRect(ctx, CGRect(x: left, y: top, width: w, height: h), 2, Ink.stoneLite, Ink.stoneDeep)
        fillStoneSpeckles(ctx, in: CGRect(x: left, y: top, width: w, height: h))
        // Timber beam accents
        ctx.setFillColor(Ink.woodDeep.cgColor)
        ctx.fill(CGRect(x: left + 2, y: top + 8, width: w - 4, height: 2.5))
        paintGable(ctx, left: left - 2, wallTop: top, width: w + 4, height: 14, color: Ink.terracotta, overhang: 3)
        // Grand door
        roundRect(ctx, CGRect(x: rect.midX - 7, y: top + 12, width: 14, height: h - 12), 1.5, Ink.woodDeep, nil)
        ctx.setFillColor(Ink.rope.cgColor)
        ctx.fillEllipse(in: CGRect(x: rect.midX + 2, y: top + 22, width: 2.5, height: 2.5))
        paintWindow(ctx, CGRect(x: left + 6, y: top + 12, width: 8, height: 7))
        paintWindow(ctx, CGRect(x: left + w - 14, y: top + 12, width: 8, height: 7))
        // Banners
        for dx in [-20.0, 18.0] as [CGFloat] {
            ctx.setFillColor(Ink.woodDeep.cgColor)
            ctx.fill(CGRect(x: rect.midX + dx, y: top - 4, width: 2, height: 16))
            ctx.setFillColor((dx < 0 ? Ink.teal : Ink.awning).cgColor)
            ctx.fill(CGRect(x: rect.midX + dx + 2, y: top - 2, width: 9, height: 6))
        }
        if level >= 2 {
            // Side wing
            roundRect(ctx, CGRect(x: left - 10, y: top + 10, width: 12, height: 16), 1.5, Ink.stone, Ink.stoneDeep)
            paintShed(ctx, left: left - 11, wallTop: top + 10, width: 14, tall: 7, short: 4, color: Ink.terracottaDeep)
        }
        // Market stalls at the foot of the hall (Prompt 3 market square)
        roundRect(ctx, CGRect(x: left - 2, y: rect.height - 16, width: 14, height: 6), 1, Ink.woodPale, Ink.woodDeep)
        ctx.setFillColor(Ink.awning.cgColor)
        ctx.fill(CGRect(x: left - 3, y: rect.height - 20, width: 16, height: 4))
        paintBarrel(ctx, at: left + w - 4, y: rect.height - 16)
    }

    /// Market Square — stalls, fabric awnings, produce, barrels (also composited onto Town Hall).
    private static func drawMarketSquare(_ ctx: CGContext, in rect: CGRect, level: Int) {
        ctx.setFillColor(Ink.dirtLight.withAlphaComponent(0.45).cgColor)
        ctx.fill(CGRect(x: 10, y: rect.height - 10, width: 52, height: 4))
        // Left stall
        roundRect(ctx, CGRect(x: 8, y: rect.height - 28, width: 22, height: 12), 1.5, Ink.woodPale, Ink.woodDeep)
        ctx.setFillColor(Ink.awning.cgColor)
        ctx.fill(CGRect(x: 6, y: rect.height - 34, width: 26, height: 7))
        ctx.setFillColor(Ink.awningAlt.cgColor)
        for i in 0..<3 {
            ctx.fill(CGRect(x: 8 + CGFloat(i) * 8, y: rect.height - 34, width: 4, height: 7))
        }
        // Produce
        ctx.setFillColor(Ink.leafLight.cgColor)
        ctx.fillEllipse(in: CGRect(x: 12, y: rect.height - 26, width: 5, height: 4))
        ctx.setFillColor(Ink.terracotta.cgColor)
        ctx.fillEllipse(in: CGRect(x: 20, y: rect.height - 25, width: 5, height: 4))
        // Right stall
        roundRect(ctx, CGRect(x: 40, y: rect.height - 26, width: 20, height: 10), 1.5, Ink.wood, Ink.woodDeep)
        ctx.setFillColor(Ink.tealMuted.cgColor)
        ctx.fill(CGRect(x: 38, y: rect.height - 32, width: 24, height: 6))
        paintBarrel(ctx, at: 34, y: rect.height - 18)
        paintCrate(ctx, at: 54, y: rect.height - 17)
        if level >= 2 {
            // Center table
            roundRect(ctx, CGRect(x: 28, y: rect.height - 18, width: 16, height: 3), 1, Ink.woodPale, Ink.woodDeep)
            ctx.setFillColor(Ink.awningAlt.cgColor)
            ctx.fillEllipse(in: CGRect(x: 32, y: rect.height - 22, width: 4, height: 4))
        }
    }

    // Legacy aliases — keep old CoC-named art callable as fallback.
    private static func drawBeacon(_ ctx: CGContext, in rect: CGRect, level: Int) { drawCampfireHub(ctx, in: rect, level: level) }
    private static func drawCrewCabin(_ ctx: CGContext, in rect: CGRect, level: Int) { drawFishermansHut(ctx, in: rect, level: level) }
    private static func drawDropShed(_ ctx: CGContext, in rect: CGRect, level: Int) { drawFishingDock(ctx, in: rect, level: level) }
    private static func drawHearthKitchen(_ ctx: CGContext, in rect: CGRect, level: Int) { drawLumberYard(ctx, in: rect, level: level) }
    private static func drawTimberGrove(_ ctx: CGContext, in rect: CGRect, level: Int) { drawCoastalFarm(ctx, in: rect, level: level) }
    private static func drawQuarrySpur(_ ctx: CGContext, in rect: CGRect, level: Int) { drawLighthouse(ctx, in: rect, level: level) }
    private static func drawTrainingGreen(_ ctx: CGContext, in rect: CGRect, level: Int) { drawTrainingGrounds(ctx, in: rect, level: level) }
    private static func drawBunkhouse(_ ctx: CGContext, in rect: CGRect, level: Int) { drawResidentialCottages(ctx, in: rect, level: level) }
    private static func drawStorehouse(_ ctx: CGContext, in rect: CGRect, level: Int) { drawTownHall(ctx, in: rect, level: level) }
    private static func drawHomestead(_ ctx: CGContext, in rect: CGRect, level: Int) { drawResidentialCottages(ctx, in: rect, level: level) }

    private static func drawHQ(_ ctx: CGContext, in rect: CGRect, level: Int) { drawCampfireHub(ctx, in: rect, level: level) }
    private static func drawBarracks(_ ctx: CGContext, in rect: CGRect, level: Int) { drawFishermansHut(ctx, in: rect, level: level) }
    private static func drawLodge(_ ctx: CGContext, in rect: CGRect, level: Int) { drawFishingDock(ctx, in: rect, level: level) }
    private static func drawMess(_ ctx: CGContext, in rect: CGRect, level: Int) { drawLumberYard(ctx, in: rect, level: level) }
    private static func drawFarm(_ ctx: CGContext, in rect: CGRect, level: Int) { drawCoastalFarm(ctx, in: rect, level: level) }
    private static func drawHuntingLodge(_ ctx: CGContext, in rect: CGRect, level: Int) { drawLighthouse(ctx, in: rect, level: level) }
    private static func drawGym(_ ctx: CGContext, in rect: CGRect, level: Int) { drawTrainingGrounds(ctx, in: rect, level: level) }
    private static func drawCabin(_ ctx: CGContext, in rect: CGRect, level: Int) { drawResidentialCottages(ctx, in: rect, level: level) }
    private static func drawResearchLab(_ ctx: CGContext, in rect: CGRect, level: Int) { drawTownHall(ctx, in: rect, level: level) }
    private static func drawCottage(_ ctx: CGContext, in rect: CGRect, level: Int) { drawResidentialCottages(ctx, in: rect, level: level) }

    // Legacy helpers still referenced elsewhere
    private static func drawCampfire(_ ctx: CGContext, in rect: CGRect, level: Int) {
        let cx = rect.midX
        let baseY = rect.height - 14
        ctx.setFillColor(Ink.dirtDeep.withAlphaComponent(0.55).cgColor)
        ctx.fillEllipse(in: CGRect(x: cx - 18, y: baseY - 2, width: 36, height: 10))
        for i in 0..<10 {
            let a = CGFloat(i) / 10 * .pi * 2
            let sx = cx + cos(a) * 15
            let sy = baseY + sin(a) * 5
            ctx.setFillColor((i % 2 == 0 ? Ink.stone : Ink.stoneDeep).cgColor)
            ctx.fillEllipse(in: CGRect(x: sx - 4, y: sy - 3, width: 8, height: 6))
        }
        _ = level
    }

    /// Flicker frames for the hearth — swapped by SKAction in CampScene.
    static func flameTextures(level: Int) -> [SKTexture] {
        let size = CGSize(width: 28, height: 34)
        return (0..<6).map { frame in
            texture(key: "flame-v4-l\(level)-f\(frame)", size: size) { ctx, rect in
                let sway = sin(CGFloat(frame) / 6 * .pi * 2) * 3.5
                let hMul: CGFloat = [1.0, 1.08, 0.92, 1.12, 0.96, 1.05][frame]
                let flameH = (18 + CGFloat(level) * 1.5) * hMul
                let cx = rect.midX + sway * 0.15
                let baseY = rect.height - 4

                // Soft outer glow
                ctx.setFillColor(UIColor(red: 1, green: 0.45, blue: 0.1, alpha: 0.22).cgColor)
                ctx.fillEllipse(in: CGRect(x: cx - 10, y: baseY - flameH * 0.7, width: 20, height: flameH * 0.9))

                func flamePath(width: CGFloat, height: CGFloat, lean: CGFloat) -> UIBezierPath {
                    let p = UIBezierPath()
                    let top = CGPoint(x: cx + lean, y: baseY - height)
                    p.move(to: top)
                    p.addCurve(
                        to: CGPoint(x: cx + width, y: baseY),
                        controlPoint1: CGPoint(x: cx + width + lean * 0.5, y: baseY - height * 0.55),
                        controlPoint2: CGPoint(x: cx + width + 2, y: baseY - 8)
                    )
                    p.addCurve(
                        to: CGPoint(x: cx - width, y: baseY),
                        controlPoint1: CGPoint(x: cx + 3, y: baseY + 2),
                        controlPoint2: CGPoint(x: cx - 3, y: baseY + 2)
                    )
                    p.addCurve(
                        to: top,
                        controlPoint1: CGPoint(x: cx - width - 2, y: baseY - 8),
                        controlPoint2: CGPoint(x: cx - width + lean * 0.5, y: baseY - height * 0.55)
                    )
                    return p
                }

                ctx.setFillColor(UIColor(red: 0.95, green: 0.35, blue: 0.08, alpha: 0.9).cgColor)
                ctx.addPath(flamePath(width: 9, height: flameH, lean: sway).cgPath)
                ctx.fillPath()

                ctx.setFillColor(UIColor(red: 1.0, green: 0.62, blue: 0.18, alpha: 0.95).cgColor)
                ctx.addPath(flamePath(width: 6.5, height: flameH * 0.82, lean: sway * 0.7).cgPath)
                ctx.fillPath()

                ctx.setFillColor(UIColor(red: 1.0, green: 0.92, blue: 0.55, alpha: 0.95).cgColor)
                ctx.addPath(flamePath(width: 3.5, height: flameH * 0.55, lean: sway * 0.4).cgPath)
                ctx.fillPath()

                // Ember flecks
                ctx.setFillColor(UIColor(red: 1, green: 0.85, blue: 0.4, alpha: 0.8).cgColor)
                let fleckY = baseY - flameH * (0.35 + CGFloat(frame % 3) * 0.1)
                ctx.fillEllipse(in: CGRect(x: cx + sway * 0.3 - 1, y: fleckY, width: 2, height: 2))
            }
        }
    }


    private static func drawShelter(_ ctx: CGContext, in rect: CGRect, level: Int) {
        drawBarracks(ctx, in: rect, level: level)
    }

    private static func drawWoodlot(_ ctx: CGContext, in rect: CGRect, level: Int) {
        drawFarm(ctx, in: rect, level: level)
    }

    private static func drawWell(_ ctx: CGContext, in rect: CGRect) {
        drawHuntingLodge(ctx, in: rect, level: 1)
    }

    private static func drawStorehouse(_ ctx: CGContext, in rect: CGRect) {
        drawResearchLab(ctx, in: rect, level: 1)
    }

    private static func drawHouse(
        _ ctx: CGContext,
        in rect: CGRect,
        wall: UIColor,
        roof: UIColor,
        wide: CGFloat,
        tall: CGFloat,
        chimney: Bool,
        logs: Bool = false,
        offsetX: CGFloat = 0
    ) {
        let left = rect.midX - wide / 2 + offsetX
        let top = rect.height - 12 - tall
        let wallRect = CGRect(x: left, y: top, width: wide, height: tall)
        roundRect(ctx, wallRect, 2, wall, Ink.woodDeep)
        if wall == Ink.stone || wall == Ink.stoneDeep {
            fillStoneSpeckles(ctx, in: wallRect)
        } else {
            fillWoodGrain(ctx, in: wallRect, pale: wall, mid: Ink.wood, deep: Ink.woodDeep, seed: 14)
        }
        if logs {
            ctx.setStrokeColor(Ink.woodDeep.withAlphaComponent(0.4).cgColor)
            ctx.setLineWidth(1)
            for i in 1..<4 {
                let y = top + tall * CGFloat(i) / 4
                ctx.move(to: CGPoint(x: left + 2, y: y))
                ctx.addLine(to: CGPoint(x: left + wide - 2, y: y))
            }
            ctx.strokePath()
        }
        paintRoof(ctx, left: left, wallTop: top, width: wide, height: 16, color: roof, ridge: Ink.woodDeep)
        paintDoor(ctx, CGRect(x: rect.midX - 5 + offsetX, y: top + tall * 0.35, width: 10, height: tall * 0.65))
        if chimney {
            paintChimney(ctx, x: left + wide - 12, wallTop: top)
        }
    }

    // MARK: - Walker

    static func walkerTexture(faceLeft: Bool, laden: Bool, wood: Bool, frameB: Bool) -> SKTexture {
        let key = "walk-v4-\(faceLeft)-\(laden)-\(wood)-\(frameB)"
        return texture(key: key, size: Scale.walker) { ctx, rect in
            let dir: CGFloat = faceLeft ? -1 : 1
            let bob: CGFloat = frameB ? 1.2 : 0
            let stride: CGFloat = frameB ? 3.8 : -3.8
            let cx = rect.midX
            let feet = rect.height - 4

            // Shadow
            ctx.setFillColor(Ink.shadow.cgColor)
            ctx.fillEllipse(in: CGRect(x: cx - 7, y: feet - 1, width: 14, height: 3.5))

            // Legs — plant / swing clearly so the walk reads at small size
            let backX = cx + (frameB ? 1.2 : 3.4) * dir
            let frontX = cx - (frameB ? 1.2 : 3.4) * dir
            leg(ctx, at: CGPoint(x: backX, y: feet), height: 8.5 + abs(stride) * 0.35, dir: dir)
            leg(ctx, at: CGPoint(x: frontX, y: feet - (frameB ? 0 : 1.5)), height: 8.5, dir: dir)

            // Torso
            let torsoY = feet - 18 - bob
            roundRect(ctx, CGRect(x: cx - 5.5, y: torsoY, width: 11, height: 12), 2.5, Ink.shirt, nil)
            // Belt
            ctx.setFillColor(Ink.pants.cgColor)
            ctx.fill(CGRect(x: cx - 5.5, y: torsoY + 9, width: 11, height: 2.5))

            // Arms
            ctx.setFillColor(Ink.skin.cgColor)
            let armPath = UIBezierPath(roundedRect: CGRect(x: cx - 2.5 - 6 * dir, y: torsoY + 1, width: 3, height: 8), cornerRadius: 1.5)
            ctx.addPath(armPath.cgPath)
            ctx.fillPath()
            let arm2 = UIBezierPath(roundedRect: CGRect(x: cx - 1.5 + 5 * dir, y: torsoY + 2, width: 3, height: laden ? 7 : 8), cornerRadius: 1.5)
            ctx.addPath(arm2.cgPath)
            ctx.fillPath()

            // Head
            let headY = torsoY - 8
            ctx.setFillColor(Ink.skin.cgColor)
            ctx.fillEllipse(in: CGRect(x: cx - 5, y: headY, width: 10, height: 10))
            // Hair
            ctx.setFillColor(Ink.hair.cgColor)
            ctx.fillEllipse(in: CGRect(x: cx - 4.8, y: headY - 1, width: 9.6, height: 5))
            // Nose + eye
            ctx.setFillColor(Ink.skin.cgColor)
            ctx.fillEllipse(in: CGRect(x: cx + 1.5 * dir, y: headY + 3.5, width: 3, height: 3))
            ctx.setFillColor(Ink.hair.cgColor)
            ctx.fillEllipse(in: CGRect(x: cx + 1.2 * dir, y: headY + 3, width: 1.6, height: 1.6))

            if laden {
                let haul = wood ? Ink.woodPale : Ink.stone
                for i in 0..<3 {
                    roundRect(
                        ctx,
                        CGRect(x: cx + (wood ? 2 : 3) * dir, y: torsoY + 2 - CGFloat(i) * 2.6, width: wood ? 11 : 8, height: wood ? 3.4 : 4),
                        1,
                        haul,
                        Ink.woodDeep
                    )
                }
            }
        }
    }

    private static func leg(_ ctx: CGContext, at foot: CGPoint, height: CGFloat, dir: CGFloat) {
        ctx.setFillColor(Ink.pants.cgColor)
        let r = UIBezierPath(roundedRect: CGRect(x: foot.x - 1.8, y: foot.y - height, width: 3.6, height: height), cornerRadius: 1.5)
        ctx.addPath(r.cgPath)
        ctx.fillPath()
        ctx.setFillColor(Ink.hair.cgColor)
        ctx.fillEllipse(in: CGRect(x: foot.x - 2.4, y: foot.y - 2, width: 5, height: 2.4))
        _ = dir
    }

    // MARK: - Tree

    static func treeTexture(variant: Int) -> SKTexture {
        texture(key: "tree-v4-\(variant)", size: Scale.tree) { ctx, rect in
            ctx.setFillColor(Ink.shadow.cgColor)
            ctx.fillEllipse(in: CGRect(x: rect.midX - 10, y: rect.height - 5, width: 20, height: 4))

            // Trunk bark
            let trunk = CGRect(x: rect.midX - 3.5, y: rect.height - 24, width: 7, height: 20)
            ctx.saveGState()
            ctx.addPath(UIBezierPath(roundedRect: trunk, cornerRadius: 1.5).cgPath)
            ctx.clip()
            fillBark(ctx, in: trunk, level: 1)
            ctx.restoreGState()

            let layers = variant.isMultiple(of: 2) ? [30, 24, 18, 12] : [28, 22, 16, 10]
            for (i, w) in layers.enumerated() {
                let y = rect.height - 22 - CGFloat(i) * 9
                let canopy = CGRect(x: rect.midX - CGFloat(w) / 2, y: y - CGFloat(w) * 0.55, width: CGFloat(w), height: CGFloat(w) * 0.7)
                ctx.setFillColor((i % 2 == 0 ? Ink.leaf : Ink.leafLight).cgColor)
                triangle(ctx, canopy)
                // Soft shade on one side
                ctx.setFillColor(Ink.grassDeep.withAlphaComponent(0.15).cgColor)
                triangle(ctx, CGRect(x: canopy.minX, y: canopy.minY, width: canopy.width * 0.45, height: canopy.height))
            }
        }
    }

    // MARK: - Drawing helpers

    private static func triangle(_ ctx: CGContext, _ r: CGRect) {
        ctx.move(to: CGPoint(x: r.midX, y: r.minY))
        ctx.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        ctx.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        ctx.closePath()
        ctx.fillPath()
    }

    private static func trianglePath(_ r: CGRect) -> UIBezierPath {
        let p = UIBezierPath()
        p.move(to: CGPoint(x: r.midX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        p.close()
        return p
    }

    private static func roundRect(_ ctx: CGContext, _ r: CGRect, _ radius: CGFloat, _ fill: UIColor, _ stroke: UIColor?) {
        let path = UIBezierPath(roundedRect: r, cornerRadius: radius)
        ctx.setFillColor(fill.cgColor)
        ctx.addPath(path.cgPath)
        ctx.fillPath()
        if let stroke {
            ctx.setStrokeColor(stroke.withAlphaComponent(0.45).cgColor)
            ctx.setLineWidth(1)
            ctx.addPath(path.cgPath)
            ctx.strokePath()
        }
    }

    private struct Seeded {
        var state: UInt64
        init(seed: UInt64) { state = seed &* 0x9E3779B97F4A7C15 }
        mutating func next() -> Double {
            state &+= 0x9E3779B97F4A7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
            z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
            return Double(z >> 11) / Double(1 << 53)
        }
    }
}
