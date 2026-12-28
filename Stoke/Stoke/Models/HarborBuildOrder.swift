import Foundation

/// What goes up, and when. The island has a usual order, and the player can change what's next: which building, and
/// which place the island grows into. Costs go by position, never by building, so a choice can't earn or lose planks.
///
/// Only choices are saved. A choice that isn't possible is skipped for the usual build, so nothing can get stuck.
struct HarborBuildOrder: Equatable {
    private(set) var founder: HarborFounder?
    /// Chosen builds, by position. Repairs are saved as their place in the usual order, later builds as a slot code.
    private(set) var builds: [Int: Int]
    /// Chosen places, by position: an index into `HarborChapter.all`.
    private(set) var places: [Int: Int]

    /// The eleven repairs, in the order they're done.
    private let repairs: [Int]
    /// Only places where something was chosen; the rest follow `HarborChapter.order`.
    private let slots: [Int: [HarborChapter.Slot]]
    /// Only rounds of the island where a place was chosen.
    private let rounds: [Int: [Int]]

    init(founder: HarborFounder? = nil, builds: [Int: Int] = [:], places: [Int: Int] = [:]) {
        self.founder = founder
        self.builds = builds
        self.places = places

        let plan = HarborState.plan(for: founder).map(\.0)
        var left = Array(plan.indices)
        var repairs: [Int] = []
        while !left.isEmpty {
            let open = Self.openRepairs(left, plan: plan)
            let next = builds[repairs.count].flatMap { open.contains($0) ? $0 : nil } ?? left[0]
            repairs.append(next)
            left.removeAll { $0 == next }
        }
        self.repairs = repairs

        let each = HarborChapter.buildsEach, first = plan.count
        var slots: [Int: [HarborChapter.Slot]] = [:]
        for place in Set(builds.keys.filter { $0 >= first }.map { ($0 - first) / each }) {
            var left = HarborChapter.order, order: [HarborChapter.Slot] = []
            while !left.isEmpty {
                let wanted = builds[first + place * each + order.count].flatMap(HarborChapter.Slot.init(code:))
                order.append(left.remove(at: wanted.flatMap { left.firstIndex(of: $0) } ?? 0))
            }
            slots[place] = order
        }
        self.slots = slots

        let count = HarborChapter.all.count
        var rounds: [Int: [Int]] = [:]
        for round in Set(places.keys.filter { $0 >= 0 }.map { $0 / count }) {
            var left = Array(0..<count), order: [Int] = []
            while !left.isEmpty {
                order.append(left.remove(at: places[round * count + order.count].flatMap { left.firstIndex(of: $0) } ?? 0))
            }
            rounds[round] = order
        }
        self.rounds = rounds
    }

    /// The pier comes first. After that any workshop, and the next home or boat in line.
    private static func openRepairs(_ left: [Int], plan: [HarborProject.Kind]) -> [Int] {
        guard let first = left.first, plan[first] != .pier else { return Array(left.prefix(1)) }
        var hasHome = false, hasBoat = false
        return left.filter { k in
            switch plan[k] {
            case .hut: defer { hasHome = true }; return !hasHome
            case .rowboat, .fishingBoat, .sailboat: defer { hasBoat = true }; return !hasBoat
            default: return true
            }
        }
    }

    // MARK: Reading the order

    /// Which repair is done at a position, as its place in the usual order.
    func repair(at index: Int) -> Int { repairs[index] }
    /// Which position a repair is done at.
    func position(ofRepair k: Int) -> Int { repairs.firstIndex(of: k) ?? k }

    func slots(place: Int) -> [HarborChapter.Slot] { slots[place] ?? HarborChapter.order }

    func chapter(place: Int) -> HarborChapter {
        let count = HarborChapter.all.count
        return HarborChapter.all[rounds[place / count]?[place % count] ?? place % count]
    }

    /// Which place the `n`th build after the repairs belongs to, how many times round, and its step there.
    func locate(_ n: Int) -> (chapter: HarborChapter, round: Int, step: Int) {
        let place = n / HarborChapter.buildsEach
        return (chapter(place: place), place / HarborChapter.all.count, n % HarborChapter.buildsEach)
    }

    // MARK: Choosing

    struct Option: Equatable, Identifiable {
        /// What's saved when it's picked.
        let code: Int
        let project: HarborProject
        var id: Int { code }
    }

    /// Everything that could go up at a position, the usual build first. One entry means there's nothing to choose.
    func options(at index: Int) -> [Option] {
        let plan = HarborState.plan(for: founder).map(\.0)
        let codes: [Int]
        if index < plan.count {
            codes = Self.openRepairs(repairs[index...].sorted(), plan: plan)
        } else {
            let n = index - plan.count, step = n % HarborChapter.buildsEach
            var seen: [Int] = []
            let left = HarborChapter.order.reduce(into: [HarborChapter.Slot]()) { $0.append($1) }
            var gone = Array(slots(place: n / HarborChapter.buildsEach).prefix(step))
            for slot in left {
                if let k = gone.firstIndex(of: slot) { gone.remove(at: k); continue }
                if !seen.contains(slot.code) { seen.append(slot.code) }
            }
            codes = seen
        }
        return codes.map { Option(code: $0, project: choosing($0, at: index).project(at: index)) }
    }

    /// The code of what's going up at a position now.
    func code(at index: Int) -> Int {
        guard index >= repairs.count else { return repairs[index] }
        let n = index - repairs.count
        return slots(place: n / HarborChapter.buildsEach)[n % HarborChapter.buildsEach].code
    }

    func choosing(_ code: Int, at index: Int) -> HarborBuildOrder {
        var builds = builds
        builds[index] = code
        return HarborBuildOrder(founder: founder, builds: builds, places: places)
    }

    /// Places the island could grow into, the usual one first. Only until something stands there.
    func placeOptions(at index: Int, limit: Int = 3) -> [HarborChapter] {
        let n = index - repairs.count
        guard n >= 0, n % HarborChapter.buildsEach == 0 else { return [] }
        let place = n / HarborChapter.buildsEach, count = HarborChapter.all.count
        let gone = Set((place / count * count..<place).map { chapter(place: $0).index })
        return Array(HarborChapter.all.filter { !gone.contains($0.index) }.prefix(limit))
    }

    func choosing(_ chapter: HarborChapter, at index: Int) -> HarborBuildOrder {
        var places = places
        places[max(index - repairs.count, 0) / HarborChapter.buildsEach] = chapter.index
        return HarborBuildOrder(founder: founder, builds: builds, places: places)
    }

    func with(founder: HarborFounder?) -> HarborBuildOrder {
        founder == self.founder ? self : HarborBuildOrder(founder: founder, builds: builds, places: places)
    }

    // MARK: Builds

    private static let homesPerPlace = HarborChapter.order.filter { $0 == .home }.count
    private static let boatsPerPlace = HarborChapter.order.filter { $0 == .boat }.count
    private static let upgradesPerPlace = HarborChapter.order.filter { $0 == .upgrade }.count

    func kind(at index: Int) -> HarborProject.Kind {
        guard index >= repairs.count else { return HarborState.plan(for: founder)[repairs[index]].0 }
        let n = index - repairs.count
        return switch slots(place: n / HarborChapter.buildsEach)[n % HarborChapter.buildsEach] {
        case .feature: .feature
        case .home: .hut
        case .boat: .fishingBoat
        case .upgrade: .homeUpgrade
        }
    }

    /// What the build at a position does for the village. Nil for homes, boats and the pier.
    func work(at index: Int) -> HarborWork? {
        guard index >= repairs.count else { return HarborState.plan(for: founder)[repairs[index]].0.work }
        let n = index - repairs.count, place = n / HarborChapter.buildsEach
        guard case .feature(let k) = slots(place: place)[n % HarborChapter.buildsEach] else { return nil }
        return chapter(place: place).features[k].work
    }

    /// After the repairs the island grows one place at a time (see `HarborChapter`), forever.
    func project(at index: Int) -> HarborProject {
        let cost = HarborState.plankCost(at: index)
        if index < repairs.count {
            let entry = HarborState.plan(for: founder)[repairs[index]]
            return HarborProject(index: index, kind: entry.0, name: entry.1, planks: cost, repair: repairs[index])
        }
        let n = index - repairs.count
        let (chapter, round, step) = locate(n)
        let place = n / HarborChapter.buildsEach
        let order = slots(place: place), slot = order[step]
        /// How many of this kind this place has had, this one included.
        let nth = order.prefix(step + 1).filter { $0 == slot }.count
        switch slot {
        case .feature(let k):
            let feature = chapter.features[k]
            return HarborProject(index: index, kind: .feature, name: HarborChapter.ordinal(feature.name, round: round), planks: cost, feature: feature, chapter: chapter.index)
        case .home:
            return HarborProject(index: index, kind: .hut, name: "\(chapter.home) \(round * Self.homesPerPlace + nth)", planks: cost, chapter: chapter.index)
        case .boat:
            let k = place * Self.boatsPerPlace + nth - 1
            let names = HarborChapter.boatNames
            return HarborProject(index: index, kind: .fishingBoat, name: "The \(names[k % names.count])" + (k < names.count ? "" : " \(k / names.count + 1)"), planks: cost, chapter: chapter.index)
        case .upgrade:
            let (home, level) = Self.upgradeTarget(place * Self.upgradesPerPlace + nth - 1)
            let target = homeIndex(home)
            return HarborProject(index: index, kind: .homeUpgrade, name: "\(project(at: target).name), level \(level)",
                                 planks: cost, upgrades: target, level: level, chapter: chapter.index)
        }
    }

    /// Which home the `k`th upgrade improves. The first three homes reach the top level first, then each newer home in turn.
    private static func upgradeTarget(_ k: Int) -> (home: Int, level: Int) {
        if k < 6 { return (k % 3, 2 + k / 3) }
        return (3 + (k - 6) / 2, 2 + (k - 6) % 2)
    }

    /// Position of the `n`th home. Every plan repairs three, then each place adds its own.
    private func homeIndex(_ n: Int) -> Int {
        let planned = repairs.indices.filter { kind(at: $0) == .hut }
        guard n >= planned.count else { return planned[n] }
        let later = n - planned.count, place = later / Self.homesPerPlace
        let order = slots(place: place)
        let steps = order.indices.filter { order[$0] == .home }
        return repairs.count + place * HarborChapter.buildsEach + steps[later % Self.homesPerPlace]
    }
}

extension HarborChapter.Slot {
    /// How a choice is saved. Never renumber these: they're on people's phones.
    var code: Int {
        switch self {
        case .feature(let k): k
        case .home: 10
        case .boat: 11
        case .upgrade: 12
        }
    }

    init?(code: Int) {
        switch code {
        case 0..<4: self = .feature(code)
        case 10: self = .home
        case 11: self = .boat
        case 12: self = .upgrade
        default: return nil
        }
    }
}

extension HarborState {
    /// What could go up now, the usual build first.
    var buildOptions: [HarborBuildOrder.Option] { isCampStage ? [] : order.options(at: currentProject.index) }
    var canChooseBuild: Bool { buildOptions.count > 1 }
    /// Places the island could grow into next. Empty once something stands in the current one.
    var placeOptions: [HarborChapter] { isCampStage ? [] : order.placeOptions(at: currentProject.index) }

    /// What a build does for the island, in a few words.
    func benefit(of project: HarborProject) -> String {
        switch project.kind {
        case .hut: "A home for 2 more people."
        case .rowboat, .fishingBoat, .sailboat: economy.fishers >= boats && villagers > boats + 1 ? "One more boat out, so every point catches more fish." : "Another boat, once someone's free to sail it."
        case .homeUpgrade: project.level >= Self.maxHomeLevel ? "As grand as a house gets." : "A bigger, taller house on the same plot."
        case .dryingRack: "Sharks can't reach smoked fish, so raids take half."
        case .market: "A stall for the day's catch.\(gain(from: project.kind.work))"
        case .quarry: "Stone for cool, dry cellars.\(gain(from: project.kind.work))"
        case .lumberCamp: "Timber for bigger sheds.\(gain(from: project.kind.work))"
        case .netRack: "Mended nets catch more.\(gain(from: project.kind.work))"
        case .boardwalk: "The catch comes in faster.\(gain(from: project.kind.work))"
        case .pier: "Everything starts at the water."
        case .feature: project.feature.map { "\($0.line)\(gain(from: $0.work))" } ?? ""
        }
    }

    /// " +2% food.", or nothing once a job adds all it can.
    private func gain(from work: HarborWork?) -> String {
        guard let work else { return "" }
        let more = work.percent(economy.works[work] + 1) - work.percent(economy.works[work])
        return more > 0 ? " \(work.gain(more))." : ""
    }
}
