import CoreGraphics
import Foundation
import simd

/// What the photo is of. Decides how Grade edits it.
enum SubjectKind: String, Codable, CaseIterable, Identifiable {
    case person = "Person"
    case thing = "Animal or thing"
    case scenery = "Scenery"
    var id: Self { self }
}

enum SceneMood: String, Codable, CaseIterable, Identifiable {
    case natural = "Natural"
    case golden = "Golden"
    case moody = "Moody"
    case cinema = "Cinema"
    var id: Self { self }
}

/// The parts of a photo that each get their own edit.
enum ScenePart: String, Codable, CaseIterable, Identifiable {
    case subject, background, sky, water, greenery, path, foreground, glow, accent, shade
    var id: Self { self }

    var name: String {
        switch self {
        case .subject: return "Subject"
        case .background: return "Background"
        case .sky: return "Sky"
        case .water: return "Water"
        case .greenery: return "Greenery"
        case .path: return "Path"
        case .foreground: return "Foreground"
        case .glow: return "Light glow"
        case .accent: return "Brought out"
        case .shade: return "Toned down"
        }
    }

    var color: RGB {
        switch self {
        case .subject: return RGB(1, 0.3, 0.3)
        case .background: return RGB(0.6, 0.4, 1)
        case .sky: return RGB(0.3, 0.7, 1)
        case .water: return RGB(0.1, 0.9, 0.8)
        case .greenery: return RGB(0.4, 0.9, 0.3)
        case .path: return RGB(1, 0.6, 0.2)
        case .foreground: return RGB(0.2, 0.4, 1)
        case .glow: return RGB(1, 0.85, 0.2)
        case .accent: return RGB(1, 0.95, 0.8)
        case .shade: return RGB(0.12, 0.12, 0.3)
        }
    }
}

/// One change the user made to what's in focus.
enum FocusMark: Codable, Hashable {
    case tap(SIMD2<Float>)
    case loop([SIMD2<Float>])
    case paint(MaskStroke)
}

/// A scene-aware edit: what the photo is of, where the light is, and how strongly each part is edited.
struct SceneEdit: Codable, Hashable {
    /// The imported photo's file name, which its scene map is kept beside.
    var photo: String
    var kind: SubjectKind
    var mood: SceneMood = .natural
    var strength: Float = 1
    var light: SIMD2<Float>
    var focus: [FocusMark] = []
    var accent: [MaskStroke] = []
    var shade: [MaskStroke] = []
    var amounts: [String: Float] = [:]

    init(photo: String, kind: SubjectKind, light: SIMD2<Float>) {
        self.photo = photo
        self.kind = kind
        self.light = light
    }

    init(from decoder: Decoder) throws {
        let box = try decoder.container(keyedBy: CodingKeys.self)
        photo = try box.decode(String.self, forKey: .photo)
        kind = (try? box.decode(SubjectKind.self, forKey: .kind)) ?? .scenery
        mood = (try? box.decode(SceneMood.self, forKey: .mood)) ?? .natural
        strength = (try? box.decode(Float.self, forKey: .strength)) ?? 1
        light = (try? box.decode(SIMD2<Float>.self, forKey: .light)) ?? SIMD2(0.7, 0.2)
        focus = (try? box.decode([FocusMark].self, forKey: .focus)) ?? []
        accent = (try? box.decode([MaskStroke].self, forKey: .accent)) ?? []
        shade = (try? box.decode([MaskStroke].self, forKey: .shade)) ?? []
        amounts = (try? box.decode([String: Float].self, forKey: .amounts)) ?? [:]
    }

    func amount(_ part: ScenePart) -> Float { amounts[part.rawValue] ?? 1 }
    mutating func setAmount(_ part: ScenePart, _ value: Float) { amounts[part.rawValue] = value }
}

/// A scene map unpacked into grids, with Grade's guesses about subject and light.
final class SceneRead: @unchecked Sendable {
    let map: SceneMap
    let width: Int
    let height: Int
    let colors: [RGB]
    let luma: Grid
    let depth: Grid
    let attention: Grid
    let groups: [SceneGroup]
    let subjects: [UInt8]

    init(_ map: SceneMap) {
        self.map = map
        width = map.width
        height = map.height
        let bytes = [UInt8](map.rgb)
        let n = map.count
        var colors = [RGB](repeating: .zero, count: n)
        for i in 0..<n { colors[i] = RGB(Float(bytes[i * 3]), Float(bytes[i * 3 + 1]), Float(bytes[i * 3 + 2])) / 255 }
        self.colors = colors
        luma = Grid(width: map.width, height: map.height, values: colors.map(ColorMath.luma))
        depth = map.grid(map.depth)
        attention = map.grid(map.attention)
        groups = map.groups.map { SceneGroup(rawValue: $0) ?? .unknown }
        subjects = [UInt8](map.subjects)
    }

    var aspect: Float { Float(width) / Float(height) }
    func empty(_ fill: Float = 0) -> Grid { Grid(width: width, height: height, fill: fill) }
    func each(_ f: (Int, SIMD2<Float>) -> Float) -> Grid { Grid.mapped(width, height, f) }
    func region(_ wanted: SceneGroup...) -> Grid { empty().replacing(groups.map { wanted.contains($0) ? 1 : 0 }) }

    /// A steeple stays usable when the building label spills across the rest of the frame.
    func compactBuilding() -> Grid {
        let raw = region(.building)
        guard let box = raw.bounds, box.width >= 0.55, raw.share > 0.02 else { return raw }
        var col = [Float](repeating: 0, count: width)
        for i in 0..<raw.count where raw.values[i] > 0.5 { col[i % width] += 1 }
        guard let peak = col.indices.max(by: { col[$0] < col[$1] }), col[peak] > Float(height) * 0.28 else { return empty() }
        let floor = col[peak] * 0.4
        var lo = peak, hi = peak
        while lo > 0, col[lo - 1] >= floor { lo -= 1 }
        while hi < width - 1, col[hi + 1] >= floor { hi += 1 }
        let span = Float(hi - lo + 1) / Float(width)
        guard span < 0.48 else { return empty() }
        return each { i, _ in
            let x = i % width
            return raw.values[i] * (x >= lo && x <= hi ? 1 : 0)
        }
    }
    func share(_ group: SceneGroup) -> Float { map.share(of: group) }

    /// Average color and brightness inside a mask.
    func measure(_ mask: Grid) -> (color: RGB, luma: Float, low: Float, high: Float, share: Float) {
        var sum = RGB.zero, total: Float = 0
        var samples: [Float] = []
        for i in 0..<mask.count where mask.values[i] > 0.35 {
            let w = mask.values[i]
            sum += colors[i] * w
            total += w
            samples.append(luma.values[i])
        }
        guard total > 0 else { return (RGB(repeating: 0.5), 0.5, 0.3, 0.7, 0) }
        samples.sort()
        let color = sum / total
        return (color, samples[samples.count / 2], samples[samples.count / 10], samples[samples.count * 9 / 10], mask.share)
    }

    // MARK: Guesses

    var guess: (kind: SubjectKind, light: SIMD2<Float>) {
        let kind = guessedKind()
        let subject = autoSubject(kind)
        return (kind, guessedLight(subject))
    }

    private func guessedKind() -> SubjectKind {
        let people = region(.person)
        let faceSize = map.faces.map { $0.box.z }.max() ?? 0
        // A dark animal on a bright backdrop is sometimes labeled as a person.
        if share(.animal) > 0.08, share(.animal) > people.share * 1.5, faceSize < 0.04 { return .thing }
        if (people.share > 0.04 && people.bounds.map { $0.height > 0.15 } == true) || faceSize > 0.04 { return .person }
        // A runner on a trail can be only a few pixels tall and still be the subject.
        if people.share > 0.0005, share(.greenery) > 0.45, share(.sky) < 0.12,
           let box = people.bounds, box.height > 0.03, box.height < 0.22, box.width < 0.2,
           let c = people.centroid, c.x > 0.22, c.x < 0.78, c.y > 0.28, c.y < 0.82 {
            return .person
        }
        if share(.animal) > 0.004 || share(.food) > 0.04 { return .thing }
        if let id = mainInstance() {
            let mask = instance(id)
            let inside = groups(in: mask)
            let thingish = inside[.object, default: 0] + inside[.food, default: 0] + inside[.flower, default: 0]
            let scenic = ([SceneGroup.sky, .water, .greenery, .rock, .ground, .snow, .road, .building] as [SceneGroup]).reduce(Float(0)) { $0 + inside[$1, default: 0] }
            if mask.share > 0.02, mask.share < 0.6, thingish > 0.4 || (scenic < 0.5 && mask.share > 0.05) { return .thing }
            return .scenery
        }
        let objects = region(.object)
        if objects.share > 0.04, objects.share < 0.6, let c = objects.centroid, c.x > 0.15, c.x < 0.85, c.y > 0.15, c.y < 0.85,
           let b = objects.bounds, b.minX > 0.02 || b.maxX < 0.98 { return .thing }
        return .scenery
    }

    func groups(in mask: Grid) -> [SceneGroup: Float] {
        var out: [SceneGroup: Float] = [:]
        var total: Float = 0
        for i in 0..<mask.count where mask.values[i] > 0.5 {
            out[groups[i], default: 0] += 1
            total += 1
        }
        return total > 0 ? out.mapValues { $0 / total } : [:]
    }

    private func instance(_ id: UInt8) -> Grid { empty().replacing(subjects.map { $0 == id ? 1 : 0 }) }

    /// The foreground subject the eye goes to most.
    private func mainInstance() -> UInt8? {
        var score: [UInt8: Float] = [:]
        for i in subjects.indices where subjects[i] > 0 { score[subjects[i], default: 0] += 0.2 + attention.values[i] }
        return score.max { $0.value < $1.value }?.key
    }

    /// Where the light comes from: the middle of the brightest area, preferring the sky and the top of the frame.
    private func guessedLight(_ subject: Grid) -> SIMD2<Float> {
        let soft = luma.blurred(max(width, height) / 14)
        let center = subject.centroid ?? SIMD2(0.5, 0.55)
        let hasSky = share(.sky) > 0.08
        var scores = [Float](repeating: -1, count: soft.count)
        for i in 0..<soft.count {
            let p = soft.point(i)
            guard p.y < 0.7 else { continue }
            let c = colors[i]
            scores[i] = soft.values[i] + max(0, c.x - c.z) * 0.2 + (hasSky && groups[i] == .sky ? 0.1 : 0) - p.y * 0.15 - subject.values[i] * 0.4
        }
        let top = scores.max() ?? 1
        var sum = SIMD2<Float>.zero, total: Float = 0
        for i in 0..<scores.count where scores[i] > top - 0.12 {
            let w = (scores[i] - (top - 0.12)) + 0.001
            sum += soft.point(i) * w
            total += w
        }
        var spot = total > 0 ? sum / total : SIMD2(0.7, 0.2)
        // A closed forest has no sky. The light is the brighter side of the canopy.
        if share(.greenery) > 0.55, share(.sky) < 0.08 {
            var left: Float = 0, right: Float = 0, ln: Float = 0, rn: Float = 0
            for i in 0..<luma.count {
                let p = luma.point(i)
                guard p.y < 0.38 else { continue }
                if p.x < 0.5 { left += luma.values[i]; ln += 1 } else { right += luma.values[i]; rn += 1 }
            }
            let brighterRight = right / max(rn, 1) >= left / max(ln, 1)
            spot = SIMD2(brighterRight ? 0.78 : 0.22, 0.16)
        }
        // Light straight on top of the subject gives a flat edit, so it moves off to one side.
        if simd_distance(spot, center) < 0.2 { spot = SIMD2(center.x < 0.5 ? 0.75 : 0.25, max(0.12, center.y - 0.3)) }
        return simd_clamp(spot, SIMD2(repeating: 0.1), SIMD2(repeating: 0.9))
    }

    // MARK: Subject

    func autoSubject(_ kind: SubjectKind) -> Grid {
        switch kind {
        case .person:
            var people = region(.person)
            // A face box fills a missed chin or hair edge. It stays on the person, not the background around them.
            let nearPerson = people.share > 0.002 ? people.dilated(3) : empty(1)
            for face in map.faces {
                let faceFill = ellipse(face.box, grow: 1.05).zip(nearPerson) { $0 * $1 }
                people = people.zip(faceFill) { max($0, $1) }
            }
            if people.share > 0.0005 {
                // Vision's cut-out has cleaner edges than the scene model's labels.
                let ids = Set(subjects.indices.filter { subjects[$0] > 0 && people.values[$0] > 0.5 }.map { subjects[$0] })
                var merged = people
                for id in ids {
                    let cut = instance(id)
                    let overlap = cut.zip(people) { $0 * $1 }.share
                    if overlap > cut.share * 0.5 { merged = merged.zip(cut) { max($0, $1) } }
                }
                // Other people in the frame stay in the background. The subject is the person the photo is about.
                let main = mainPerson(in: merged)
                if main.share > 0.01 { merged = main }
                let raw = merged
                merged = grown(closeToSubject(merged), within: raw)
                // A bike, ball, or bar the person is holding belongs with them.
                let ride = region(.object)
                if ride.share > 0.01, ride.share < 0.45 {
                    let beside = ride.zip(merged.dilated(3)) { $0 * ($1 > 0.2 ? 1 : 0) }
                    if beside.share > 0.004 { merged = merged.zip(beside) { max($0, $1) } }
                }
                // A distant runner is only a few pixels. Grow the cut-out to the figure so the lift can land.
                if merged.share < 0.012, let box = people.bounds {
                    let figure = ellipse(SIMD4(Float(box.minX), Float(box.minY), Float(box.width), Float(box.height)), grow: 1.7)
                    merged = merged.zip(figure) { max($0, $1) }
                }
                return filled(merged)
            }
            return autoSubject(.thing)
        case .thing:
            if let id = mainInstance() {
                var mask = instance(id)
                // Other cut-outs of the same kind belong too: two cows, a plate of food.
                let lead = groups(in: mask).max { $0.value < $1.value }?.key
                for other in Set(subjects) where other > 0 && other != id {
                    let cut = instance(other)
                    if let lead, groups(in: cut)[lead, default: 0] > 0.5, cut.share > mask.share * 0.25 { mask = mask.zip(cut) { max($0, $1) } }
                }
                return mask
            }
            for group in [SceneGroup.animal, .food, .object, .flower, .person] where share(group) > 0.01 {
                return group == .flower ? refined(region(group)) : region(group)
            }
            return spotlight(attentionPeak())
        case .scenery:
            // In a landscape the focus is a soft pool of light on whatever the eye goes to.
            var landmark = empty()
            for group in [SceneGroup.person, .animal, .object, .food, .building] {
                let g = group == .building ? compactBuilding() : region(group)
                // A church or tower can fill a good part of the frame and still be the subject.
                let limit: Float = group == .building ? 0.46 : 0.05
                let tall = group != .building || (g.bounds.map { $0.height > $0.width * 0.7 && $0.width < 0.55 } ?? false)
                let floor: Float = group == .person ? 0.0005 : 0.0008
                if tall, g.share > floor, g.share < limit, let c = g.centroid, c.x > 0.12, c.x < 0.88, c.y > 0.15, c.y < 0.9 {
                    landmark = g
                    break
                }
            }
            if landmark.share == 0, let id = mainInstance() {
                let cut = instance(id)
                if cut.share < 0.3, cut.share > 0.003 { landmark = cut }
            }
            let spot = landmark.centroid ?? attentionPeak()
            var pool = spotlight(spot, radius: landmark.share > 0 ? 0.16 : 0.3)
            if landmark.share == 0 {
                // The pool settles onto the ground or water under it instead of staying a circle.
                let (x, y) = luma.index(spot)
                let under = flood(from: y * width + x, strict: false).blurred(max(2, max(width, height) / 30))
                if under.share > 0.01 { pool = pool.zip(under) { $0 * (0.45 + 0.55 * $1) } }
            }
            let focus = pool.zip(region(.sky).blurred(2)) { $0 * (1 - $1) }.zip(landmark) { max($0, $1) }
            // Trees around a road, peak or tower are the surround. Lifting them with the subject keeps the forest flat.
            if landmark.share == 0 || groups(in: landmark)[.greenery, default: 0] < 0.45 {
                return focus.zip(region(.greenery)) { $0 * (1 - $1) }
            }
            return focus
        }
    }

    private func attentionPeak() -> SIMD2<Float> {
        if attention.share < 0.01 { return SIMD2(0.5, 0.5) }
        let soft = attention.blurred(max(width, height) / 16)
        var best = -Float.infinity, spot = SIMD2<Float>(0.5, 0.5)
        for i in soft.values.indices {
            let p = soft.point(i)
            let away = simd_distance(p, SIMD2(0.5, 0.5))
            let s = soft.values[i] - away * 0.6 - (groups[i] == .sky ? 0.3 : 0)
            if s > best { best = s; spot = p }
        }
        return spot
    }

    func spotlight(_ center: SIMD2<Float>, radius: Float = 0.28) -> Grid {
        each { _, p in
            let d = simd_length((p - center) * SIMD2(aspect, 1)) / max(aspect, 1) / radius
            return 1 - ColorMath.smoothstep(0.35, 1, d)
        }
    }

    func ellipse(_ box: SIMD4<Float>, grow: Float) -> Grid {
        let c = SIMD2(box.x + box.z / 2, box.y + box.w / 2)
        let r = SIMD2(max(box.z, 0.005), max(box.w, 0.005)) / 2 * grow
        return each { _, p in 1 - ColorMath.smoothstep(0.7, 1.1, simd_length((p - c) / r)) }
    }

    /// Keeps the person the photo is about, and leaves other people in the background.
    private func mainPerson(in people: Grid) -> Grid {
        var ids: [UInt8: Float] = [:]
        for i in subjects.indices where subjects[i] > 0 && people.values[i] > 0.4 {
            ids[subjects[i], default: 0] += 0.2 + attention.values[i]
        }
        if ids.count > 1, let best = ids.max(by: { $0.value < $1.value })?.key {
            let cut = instance(best).dilated(1)
            let kept = people.zip(cut) { $0 * ($1 > 0.2 ? 1 : 0) }
            if kept.share > 0.01 { return kept }
        }
        var labels = [Int](repeating: 0, count: people.count)
        var scores: [Int: Float] = [:]
        var next = 1
        for start in people.values.indices where people.values[start] > 0.45 && labels[start] == 0 {
            var queue = [start]
            labels[start] = next
            var head = 0
            var score: Float = 0
            while head < queue.count {
                let i = queue[head]
                head += 1
                score += 0.15 + attention.values[i] + people.values[i]
                let x = i % width, y = i / width
                for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] where nx >= 0 && ny >= 0 && nx < width && ny < height {
                    let n = ny * width + nx
                    if labels[n] == 0, people.values[n] > 0.45 {
                        labels[n] = next
                        queue.append(n)
                    }
                }
            }
            scores[next] = score
            next += 1
        }
        guard let best = scores.max(by: { $0.value < $1.value })?.key, scores.count > 1 else { return people }
        let kept = people.zip(empty().replacing(labels.map { $0 == best ? 1 : 0 })) { $0 * $1 }
        return kept.share > 0.01 ? kept : people
    }

    /// Drops mask pixels that sit behind the person. A loose cut-out that includes the floor is what leaves the aura.
    private func closeToSubject(_ mask: Grid) -> Grid {
        guard mask.share > 0.01 else { return mask }
        var best = -1
        var bestScore: Float = -1
        for i in mask.values.indices where mask.values[i] > 0.5 {
            let score = attention.values[i] + mask.values[i] * 0.05
            if score > bestScore { bestScore = score; best = i }
        }
        guard best >= 0 else { return mask }
        var depths: [Float] = []
        let sx = best % width, sy = best / width
        for dy in -4...4 {
            for dx in -4...4 {
                let x = sx + dx, y = sy + dy
                guard x >= 0, y >= 0, x < width, y < height else { continue }
                let i = y * width + x
                if mask.values[i] > 0.5 { depths.append(depth.values[i]) }
            }
        }
        guard !depths.isEmpty else { return mask }
        depths.sort()
        let mid = depths[depths.count / 2]
        // Depth Anything is nearer when the value is larger. Background people and the far floor fall away.
        let kept = mask.zip(depth) { m, d in m > 0.2 && d + 0.16 >= mid ? m : 0 }
        // Keep the piece attached to the attention peak, so a nearer stranger does not come along.
        var labels = [Int](repeating: 0, count: kept.count)
        var queue = [best]
        labels[best] = 1
        var head = 0
        if kept.values[best] < 0.2 {
            // The peak fell outside the depth band. Keep the depth band rather than an empty subject.
            return kept.share > mask.share * 0.35 ? kept : mask
        }
        while head < queue.count {
            let i = queue[head]
            head += 1
            let x = i % width, y = i / width
            for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] where nx >= 0 && ny >= 0 && nx < width && ny < height {
                let n = ny * width + nx
                if labels[n] == 0, kept.values[n] > 0.2 {
                    labels[n] = 1
                    queue.append(n)
                }
            }
        }
        let main = kept.zip(empty().replacing(labels.map { $0 == 1 ? 1 : 0 })) { $0 * $1 }
        return main.share > mask.share * 0.28 ? main : mask
    }

    /// Pulls a loose subject edge back onto the person. Background pixels caught in the fringe are what make the aura.
    func tightened(_ mask: Grid) -> Grid {
        guard mask.share > 0.002 else { return mask }
        let radius = 3
        var out = mask
        for y in 0..<height {
            for x in 0..<width {
                let i = y * width + x
                let m = mask.values[i]
                guard m > 0.12, m < 0.92 else { continue }
                var inside = RGB.zero, outside = RGB.zero
                var inCount: Float = 0, outCount: Float = 0
                for dy in -radius...radius {
                    for dx in -radius...radius {
                        let nx = x + dx, ny = y + dy
                        guard nx >= 0, ny >= 0, nx < width, ny < height else { continue }
                        let n = ny * width + nx
                        if mask.values[n] > 0.82 {
                            inside += colors[n]
                            inCount += 1
                        } else if mask.values[n] < 0.12 {
                            outside += colors[n]
                            outCount += 1
                        }
                    }
                }
                guard inCount > 2, outCount > 2 else { continue }
                let toInside = simd_distance(colors[i], inside / inCount)
                let toOutside = simd_distance(colors[i], outside / outCount)
                if toOutside + 0.015 < toInside {
                    out.values[i] = min(m, 0.05)
                } else if toInside + 0.02 < toOutside {
                    out.values[i] = max(m, 0.88)
                }
            }
        }
        // A hard edge still spills when the cut-out itself is a pixel or two too wide. Pull those edge pixels back if they match the background.
        let hard = out
        for y in 0..<height {
            for x in 0..<width {
                let i = y * width + x
                guard hard.values[i] > 0.55 else { continue }
                var edge = false
                for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] where nx >= 0 && ny >= 0 && nx < width && ny < height {
                    if hard.values[ny * width + nx] < 0.25 { edge = true }
                }
                guard edge else { continue }
                var inside = RGB.zero, outside = RGB.zero
                var inCount: Float = 0, outCount: Float = 0
                for dy in -radius...radius {
                    for dx in -radius...radius {
                        let nx = x + dx, ny = y + dy
                        guard nx >= 0, ny >= 0, nx < width, ny < height else { continue }
                        let n = ny * width + nx
                        if hard.values[n] > 0.82 { inside += colors[n]; inCount += 1 }
                        else if hard.values[n] < 0.12 { outside += colors[n]; outCount += 1 }
                    }
                }
                guard inCount > 2, outCount > 2 else { continue }
                let toInside = simd_distance(colors[i], inside / inCount)
                let toOutside = simd_distance(colors[i], outside / outCount)
                if toOutside + 0.01 < toInside { out.values[i] = 0.04 }
            }
        }
        return out.share > mask.share * 0.45 ? out : mask
    }

    /// Grows the tight subject back onto hair, fingers, and a held ball, and stops where the photo turns into background.
    private func grown(_ seed: Grid, within original: Grid) -> Grid {
        var out = seed
        for _ in 0..<5 {
            var next = out
            for y in 1..<height - 1 {
                for x in 1..<width - 1 {
                    let i = y * width + x
                    guard original.values[i] > 0.45, out.values[i] < 0.35 else { continue }
                    var near = false
                    var nearDepth: Float = 0
                    var count: Float = 0
                    for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] {
                        let n = ny * width + nx
                        if out.values[n] > 0.55 {
                            near = true
                            nearDepth += depth.values[n]
                            count += 1
                        }
                    }
                    guard near, count > 0 else { continue }
                    if abs(depth.values[i] - nearDepth / count) < 0.14 {
                        next.values[i] = max(original.values[i], 0.9)
                    }
                }
            }
            out = next
        }
        return out
    }

    /// Closes small gaps inside the subject, such as a ball the depth cut punched through.
    private func filled(_ mask: Grid) -> Grid {
        var out = mask
        for y in 1..<height - 1 {
            for x in 1..<width - 1 {
                let i = y * width + x
                guard mask.values[i] < 0.3 else { continue }
                var around: Float = 0
                for dy in -1...1 {
                    for dx in -1...1 where dx != 0 || dy != 0 {
                        if mask.values[(y + dy) * width + x + dx] > 0.6 { around += 1 }
                    }
                }
                if around >= 6 { out.values[i] = 1 }
            }
        }
        return out
    }

    func subject(for edit: SceneEdit) -> Grid {
        var mask = autoSubject(edit.kind)
        for mark in edit.focus {
            switch mark {
            case .tap(let p):
                mask = object(at: p, kind: edit.kind)
            case .loop(let points):
                let loop = raster([MaskStroke(kind: .lasso, erase: false, radius: 0, points: points)])
                mask = looped(loop, kind: edit.kind)
            case .paint(let stroke):
                let area = snapped(raster([MaskStroke(kind: .brush, erase: false, radius: stroke.radius, points: stroke.points)]))
                mask = stroke.erase ? mask.zip(area) { $0 * (1 - $1) } : mask.zip(area) { max($0, $1) }
            }
        }
        let chosen = mask.share > 0.0005 ? mask : autoSubject(edit.kind)
        return edit.kind == .scenery ? chosen : tightened(chosen)
    }

    /// Whatever is under a tap.
    func object(at p: SIMD2<Float>, kind: SubjectKind) -> Grid {
        var (x, y) = luma.index(p)
        // Fingers land beside thin things. Nearby foreground wins over sky, water and walls.
        let backdrop: Set<SceneGroup> = [.sky, .water, .indoor, .building, .ground, .road, .snow, .greenery]
        if kind != .scenery, subjects[y * width + x] == 0, backdrop.contains(groups[y * width + x]) {
            let r = max(2, width / 28)
            var best = Int.max
            let (ox, oy) = (x, y)
            for dy in -r...r {
                for dx in -r...r {
                    let nx = ox + dx, ny = oy + dy
                    guard nx >= 0, ny >= 0, nx < width, ny < height, dx * dx + dy * dy < min(best, r * r) else { continue }
                    let n = ny * width + nx
                    if subjects[n] > 0 || !backdrop.contains(groups[n]) { best = dx * dx + dy * dy; (x, y) = (nx, ny) }
                }
            }
        }
        let i = y * width + x
        if subjects[i] > 0 {
            let cut = instance(subjects[i])
            return kind == .scenery ? cut.zip(spotlight(p, radius: 0.2)) { max($0, $1 * 0.6) } : cut
        }
        if kind == .scenery {
            let fill = flood(from: i, strict: false)
            return fill.zip(spotlight(p, radius: 0.25)) { a, b in max(b * 0.8, a * b) }
        }
        let seed = frontmost(near: i)
        if groups[seed] == .flower, let kept = flowers(at: seed) { return kept.blurred(1) }
        let fill = flood(from: seed, strict: true)
        let share = fill.share
        if share < 0.003 || share > 0.6 {
            // A region that runs off into the whole photo isn't one object.
            return spotlight(luma.point(seed), radius: 0.2).zip(fill.share > 0.003 ? fill : empty(1)) { $0 * $1 }
        }
        return (trimmed.contains(groups[seed]) ? refined(fill) : fill).blurred(1)
    }

    /// A tap on open sky or water moves to whatever stands in front of it nearby.
    private func frontmost(near i: Int) -> Int {
        guard groups[i] == .sky || groups[i] == .water else { return i }
        let r = max(3, max(width, height) / 20)
        let ox = i % width, oy = i / width
        var best = i, score: Float = 0.25
        for dy in -r...r {
            for dx in -r...r {
                let x = ox + dx, y = oy + dy
                guard x >= 0, y >= 0, x < width, y < height else { continue }
                let n = y * width + x
                let away = Float(dx * dx + dy * dy) / Float(r * r)
                guard away <= 1 else { continue }
                let differs = simd_distance(colors[n], colors[i]) + max(0, depth.values[n] - depth.values[i])
                let s = differs - away * 0.3 + (groups[n] != groups[i] ? 0.2 : 0)
                if s > score { score = s; best = n }
            }
        }
        return best
    }

    private var trimmed: Set<SceneGroup> { [.flower, .greenery, .unknown] }

    /// Flowers come with sky showing through. Grow over that, then cut the sky back out.
    private func flowers(at seed: Int) -> Grid? {
        let group = groups[seed]
        var region = empty()
        var seen = [Bool](repeating: false, count: region.count)
        var queue = [seed], head = 0
        seen[seed] = true
        while head < queue.count {
            let i = queue[head]
            head += 1
            region.values[i] = 1
            let x = i % width, y = i / width
            for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] where nx >= 0 && ny >= 0 && nx < width && ny < height {
                let n = ny * width + nx
                if !seen[n] && groups[n] == group { seen[n] = true; queue.append(n) }
            }
        }
        guard region.share > 0.003, region.share < 0.4 else { return nil }
        return refined(region)
    }

    /// The scene model's outlines are loose, so bits of sky get left between branches.
    /// Anything inside a cut-out that matches what's just outside it is dropped.
    func refined(_ mask: Grid) -> Grid {
        let inside = mask.values.indices.filter { mask.values[$0] > 0.2 }
        guard inside.count > 8 else { return mask }
        let reach = max(4, max(width, height) / 24)
        let ring = mask.blurred(reach)
        var outside = [Int]()
        for i in ring.values.indices where ring.values[i] > 0.03 && mask.values[i] < 0.05 { outside.append(i) }
        guard outside.count > 8 else { return mask }

        func palette(_ cells: [Int]) -> [SIMD4<Float>] {
            let step = max(1, cells.count / 600)
            let pts = stride(from: 0, to: cells.count, by: step).map { cells[$0] }.map { SIMD4(colors[$0], depth.values[$0] * 0.6) }
            var centers = (0..<min(6, pts.count)).map { pts[$0 * pts.count / min(6, pts.count)] }
            for _ in 0..<6 {
                var sums = [SIMD4<Float>](repeating: .zero, count: centers.count)
                var counts = [Float](repeating: 0, count: centers.count)
                for p in pts {
                    var k = 0, d = Float.infinity
                    for (j, c) in centers.enumerated() where simd_distance_squared(p, c) < d { d = simd_distance_squared(p, c); k = j }
                    sums[k] += p; counts[k] += 1
                }
                centers = centers.indices.compactMap { counts[$0] > 0 ? sums[$0] / counts[$0] : nil }
            }
            return centers
        }
        let back = palette(outside)
        // The cut-out's own colors are the ones that don't match the surroundings.
        func tone(_ i: Int) -> SIMD4<Float> { SIMD4(colors[i], depth.values[i] * 0.6) }
        func nearest(_ p: SIMD4<Float>, _ set: [SIMD4<Float>]) -> Float { set.map { simd_distance(p, $0) }.min() ?? 1 }
        let gaps = inside.map { nearest(tone($0), back) }
        let cut = gaps.sorted()[gaps.count / 2]
        let own = zip(inside, gaps).filter { $0.1 >= cut }.map(\.0)
        let front = palette(own)
        guard !back.isEmpty, !front.isEmpty else { return mask }

        var out = mask
        for (n, i) in inside.enumerated() {
            let b = gaps[n], f = nearest(tone(i), front)
            let keep = ColorMath.smoothstep(-0.06, 0.04, b - f)
            out.values[i] *= keep
        }
        // Only trust the trim when it leaves a real object behind.
        return out.share > mask.share * 0.35 ? out : mask
    }

    /// Spreads from a cell over its neighbours while they stay the same kind, depth and color.
    func flood(from seed: Int, strict: Bool) -> Grid {
        let group = groups[seed]
        let d0 = depth.values[seed], c0 = colors[seed]
        var out = empty()
        var seen = [Bool](repeating: false, count: out.count)
        var queue = [seed]
        seen[seed] = true
        var head = 0
        while head < queue.count {
            let i = queue[head]
            head += 1
            out.values[i] = 1
            let x = i % width, y = i / width
            for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] where nx >= 0 && ny >= 0 && nx < width && ny < height {
                let n = ny * width + nx
                guard !seen[n] else { continue }
                let near = abs(depth.values[n] - depth.values[i]) < 0.06
                let same = groups[n] == group
                let color = simd_distance(colors[n], c0)
                let ok: Bool
                if strict {
                    let loose = group == .person || group == .animal || group == .object
                    ok = same && near && abs(depth.values[n] - d0) < 0.18 && (loose || color < (group == .flower ? 0.6 : 0.35))
                } else {
                    ok = near && ((same && color < 0.35) || color < 0.12) && abs(depth.values[n] - d0) < 0.25
                }
                if ok { seen[n] = true; queue.append(n) }
            }
        }
        return out
    }

    /// Tightens a drawn loop onto what's inside it.
    private func looped(_ loop: Grid, kind: SubjectKind) -> Grid {
        guard loop.share > 0.0005 else { return loop }
        let dilated = loop.dilated(3)
        var cut = empty()
        for id in Set(subjects) where id > 0 {
            let one = instance(id)
            let inside = one.zip(loop) { $0 * $1 }.share
            if inside > one.share * 0.45 { cut = cut.zip(one) { max($0, $1) } }
        }
        if cut.share > loop.share * 0.2 { return kind == .scenery ? cut.zip(loop.blurred(2)) { max($0, $1 * 0.6) } : cut }
        if kind == .scenery { return snapped(loop).blurred(2) }
        // Keep the most common kind and depth inside the loop, drop the scenery around it.
        let mix = groups(in: loop)
        let backdrop: Set<SceneGroup> = [.sky, .water, .greenery, .ground, .road, .indoor, .building, .snow]
        let lead = mix.filter { !backdrop.contains($0.key) && $0.value > 0.12 }.max { $0.value < $1.value }?.key
        if let lead, lead != .unknown, lead != .rock {
            let kept = region(lead).zip(dilated) { $0 * $1 }
            if kept.share > 0.001 { return (trimmed.contains(lead) ? refined(kept) : kept).blurred(1) }
        }
        return snapped(loop)
    }

    // MARK: Strokes

    func raster(_ strokes: [MaskStroke]) -> Grid {
        var bytes = [UInt8](repeating: 0, count: width * height)
        let (w, h) = (width, height)
        bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return }
            ctx.translateBy(x: 0, y: CGFloat(h))
            ctx.scaleBy(x: 1, y: -1)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            for stroke in strokes {
                let gray: CGFloat = stroke.erase ? 0 : 1
                ctx.setFillColor(gray: gray, alpha: 1)
                ctx.setStrokeColor(gray: gray, alpha: 1)
                let pts = stroke.points.map { CGPoint(x: CGFloat($0.x) * CGFloat(w), y: CGFloat($0.y) * CGFloat(h)) }
                guard let first = pts.first else { continue }
                if stroke.kind == .lasso {
                    ctx.beginPath(); ctx.addLines(between: pts); ctx.closePath(); ctx.fillPath()
                } else {
                    let d = max(1, CGFloat(stroke.radius) * 2 * CGFloat(w))
                    if pts.count == 1 {
                        ctx.fillEllipse(in: CGRect(x: first.x - d / 2, y: first.y - d / 2, width: d, height: d))
                    } else {
                        ctx.setLineWidth(d); ctx.beginPath(); ctx.addLines(between: pts); ctx.strokePath()
                    }
                }
            }
        }
        return Grid(width: w, height: h, values: bytes.map { Float($0) / 255 })
    }

    /// Lets a rough stroke settle onto the thing under it: same kind, depth and color nearby joins in,
    /// and other things the stroke clipped fall away.
    func snapped(_ stroke: Grid) -> Grid {
        guard stroke.share > 0.0002 else { return stroke }
        let info = measure(stroke)
        var d: Float = 0, total: Float = 0
        for i in 0..<stroke.count where stroke.values[i] > 0.5 { d += depth.values[i]; total += 1 }
        guard total > 0 else { return stroke }
        d /= total
        let mix = groups(in: stroke)
        let reach = max(3, max(width, height) / 28)
        let around = stroke.blurred(reach)
        let core = stroke.blurred(2)
        var out = empty()
        for i in 0..<out.count where around.values[i] > 0.02 {
            let kindFit = min(1, (mix[groups[i]] ?? 0) * 2.5)
            let depthFit = 1 - ColorMath.smoothstep(0.08, 0.25, abs(depth.values[i] - d))
            let colorFit = 1 - ColorMath.smoothstep(0.15, 0.45, simd_distance(colors[i], info.color))
            let fit = kindFit * 0.4 + depthFit * 0.35 + colorFit * 0.25
            let grow = ColorMath.smoothstep(0.62, 0.85, fit) * min(1, around.values[i] * 3)
            let keep = stroke.values[i] * ColorMath.smoothstep(0.2, 0.5, fit + 0.25 * core.values[i])
            out.values[i] = max(keep, grow)
        }
        return out.blurred(1)
    }

    func painted(_ strokes: [MaskStroke]) -> Grid {
        var out = empty()
        for stroke in strokes {
            let area = snapped(raster([MaskStroke(kind: .brush, erase: false, radius: stroke.radius, points: stroke.points)]))
            out = stroke.erase ? out.zip(area) { $0 * (1 - $1) } : out.zip(area) { max($0, $1) }
        }
        return out
    }
}

extension Grid {
    func replacing(_ values: [Float]) -> Grid { Grid(width: width, height: height, values: values) }
}
