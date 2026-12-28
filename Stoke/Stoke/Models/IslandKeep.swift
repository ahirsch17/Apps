import Foundation

/// What an update may never take away from an island.
///
/// The island is worked out from week history, so a later change to costs, the economy or the chest catalog would
/// otherwise reshape islands people have already built. Each build of the app remembers what it showed. When a new
/// build would show less for the same history, the difference is kept for good as a credit, so the next points still
/// move the island straight away.
struct IslandKeep: Codable, Equatable {
    /// Planks added on top of what the rules give.
    var planks = 0
    var landmarks = 0
    /// Nobody who lived here moves out.
    var people = 0
    var defenses = 0
    /// Side-quest builds kept, by branch.
    var branches: [String: Int] = [:]
    /// What was in each chest from a finished week, by chest id. Contents never change once pinned.
    var chests: [String: [String]] = [:]
    /// Chests from an earlier build that the rules no longer hand out. They stay.
    var keptChests: [String] = []

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        planks = max(try c.decodeIfPresent(Int.self, forKey: .planks) ?? 0, 0)
        landmarks = max(try c.decodeIfPresent(Int.self, forKey: .landmarks) ?? 0, 0)
        people = max(try c.decodeIfPresent(Int.self, forKey: .people) ?? 0, 0)
        defenses = max(try c.decodeIfPresent(Int.self, forKey: .defenses) ?? 0, 0)
        branches = try c.decodeIfPresent([String: Int].self, forKey: .branches) ?? [:]
        chests = try c.decodeIfPresent([String: [String]].self, forKey: .chests) ?? [:]
        keptChests = try c.decodeIfPresent([String].self, forKey: .keptChests) ?? []
    }

    /// A chest as it was first handed out.
    func pinned(_ chest: HarborChest) -> HarborChest {
        guard let ids = chests[chest.id] else { return chest }
        let contents = ids.compactMap { CollectibleCatalog.byID[$0] }
        guard contents.count == ids.count, !contents.isEmpty else { return chest }
        return HarborChest(id: chest.id, kind: chest.kind, weekKey: chest.weekKey, contents: contents)
    }

    /// Chests an earlier build handed out that this one wouldn't.
    func missing(from earned: [HarborChest]) -> [HarborChest] {
        guard !keptChests.isEmpty else { return [] }
        let have = Set(earned.map(\.id))
        return keptChests.compactMap { id in
            guard !have.contains(id) else { return nil }
            let parts = id.split(separator: "-")
            guard parts.count == 3, let week = Int(parts[0]), let kind = HarborChest.Kind(rawValue: String(parts[1])) else { return nil }
            let chest = pinned(HarborChest(id: id, kind: kind, weekKey: week, contents: []))
            return chest.contents.isEmpty ? nil : chest
        }
    }
}

/// The island as the last build of the app showed it.
struct IslandAnchor: Codable, Equatable {
    struct Shown: Codable, Equatable {
        var builds = 0
        var currentPlanks = 0
        var landmarks = 0
        var people = 0
        var defenses = 0
        var branches: [String: Int] = [:]
        var closedWeeks = 0
        var lifetime = 0.0

        init() {}

        init(_ state: HarborState, closedWeeks: Int) {
            builds = state.completedProjects.count
            currentPlanks = state.currentPlanks
            landmarks = state.landmarks.count
            people = state.villagers
            defenses = state.defenses.tier
            branches = Dictionary(grouping: state.branchBuilds, by: \.branch.rawValue).mapValues(\.count)
            self.closedWeeks = closedWeeks
            lifetime = state.lifetimePoints
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            builds = try c.decodeIfPresent(Int.self, forKey: .builds) ?? 0
            currentPlanks = try c.decodeIfPresent(Int.self, forKey: .currentPlanks) ?? 0
            landmarks = try c.decodeIfPresent(Int.self, forKey: .landmarks) ?? 0
            people = try c.decodeIfPresent(Int.self, forKey: .people) ?? 0
            defenses = try c.decodeIfPresent(Int.self, forKey: .defenses) ?? 0
            branches = try c.decodeIfPresent([String: Int].self, forKey: .branches) ?? [:]
            closedWeeks = try c.decodeIfPresent(Int.self, forKey: .closedWeeks) ?? 0
            lifetime = try c.decodeIfPresent(Double.self, forKey: .lifetime) ?? 0
        }
    }

    var build = ""
    var shown = Shown()
    var keep = IslandKeep()
    /// Codes of the builds already standing, so a new usual order can't swap them for something else.
    var builds: [Int] = []
    /// Places the island has already grown into.
    var places: [Int] = []
    var founder: String?
    /// How many of `builds` and `places` came from an earlier build of the app and are held in place.
    var heldBuilds = 0
    var heldPlaces = 0

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        build = try c.decodeIfPresent(String.self, forKey: .build) ?? ""
        shown = try c.decodeIfPresent(Shown.self, forKey: .shown) ?? Shown()
        keep = try c.decodeIfPresent(IslandKeep.self, forKey: .keep) ?? IslandKeep()
        builds = try c.decodeIfPresent([Int].self, forKey: .builds) ?? []
        places = try c.decodeIfPresent([Int].self, forKey: .places) ?? []
        founder = try c.decodeIfPresent(String.self, forKey: .founder)
        heldBuilds = try c.decodeIfPresent(Int.self, forKey: .heldBuilds) ?? 0
        heldPlaces = try c.decodeIfPresent(Int.self, forKey: .heldPlaces) ?? 0
    }

    static var currentBuild: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] as? String ?? "0")-\(info?["CFBundleVersion"] as? String ?? "0")"
    }

    /// The player's choices with what's already standing held in place.
    func holding(_ order: HarborBuildOrder) -> HarborBuildOrder {
        guard let founder, order.founder?.rawValue == founder, heldBuilds > 0 else { return order }
        var held = order.builds, spots = order.places
        for (index, code) in builds.prefix(heldBuilds).enumerated() where held[index] == nil { held[index] = code }
        for (place, index) in places.prefix(heldPlaces).enumerated() where spots[place] == nil { spots[place] = index }
        return HarborBuildOrder(founder: order.founder, builds: held, places: spots)
    }

    /// Takes the held builds back out, leaving only what the player chose.
    func unheld(_ order: HarborBuildOrder, chosen: HarborBuildOrder) -> HarborBuildOrder {
        guard heldBuilds > 0 else { return order }
        return HarborBuildOrder(
            founder: order.founder,
            builds: order.builds.filter { $0.key >= heldBuilds || chosen.builds[$0.key] != nil },
            places: order.places.filter { $0.key >= heldPlaces || chosen.places[$0.key] != nil }
        )
    }

    /// Whether the history on hand covers what was shown, so comparing the two is fair.
    func covers(_ state: HarborState, closedWeeks: Int) -> Bool {
        closedWeeks >= shown.closedWeeks && state.lifetimePoints + 0.01 >= shown.lifetime
    }

    /// Brings the anchor up to `build`. `island` works the island out with a given keep.
    mutating func settle(build now: String, closedWeeks: [HarborWeek], island: (IslandAnchor) -> HarborState) {
        if !build.isEmpty, build != now {
            let before = island(self)
            guard covers(before, closedWeeks: closedWeeks.count) else { return }
            heldBuilds = builds.count
            heldPlaces = places.count
            let earned = Set(before.chests.map(\.id))
            keep.keptChests += keep.chests.keys.filter { !earned.contains($0) && !keep.keptChests.contains($0) }.sorted()
            let state = island(self)
            let wanted = HarborState.planksNeeded(forBuilds: shown.builds)
                + min(max(shown.currentPlanks, 0), max(HarborState.plankCost(at: shown.builds) - 1, 0))
            if state.planksLaid < wanted { keep.planks += wanted - state.planksLaid }
            if state.landmarks.count < shown.landmarks { keep.landmarks += shown.landmarks - state.landmarks.count }
            keep.people = max(keep.people, shown.people)
            keep.defenses = max(keep.defenses, shown.defenses)
            for (branch, count) in shown.branches {
                let have = state.branchBuilds.filter { $0.branch.rawValue == branch }.count
                if have < count { keep.branches[branch, default: 0] += count - have }
            }
        }
        build = now
        let state = island(self)
        guard covers(state, closedWeeks: closedWeeks.count) || shown.closedWeeks == 0 else { return }
        shown = Shown(state, closedWeeks: closedWeeks.count)

        let finished = Set(closedWeeks.map(\.key).filter { $0 > 0 })
        for chest in state.chests where finished.contains(chest.weekKey) && keep.chests[chest.id] == nil {
            keep.chests[chest.id] = chest.contents.map(\.id)
        }
        if let who = state.founder?.rawValue {
            if founder != who { builds = []; places = []; heldBuilds = 0; heldPlaces = 0 }
            founder = who
            let count = state.completedProjects.count
            if count >= builds.count {
                builds = (0..<count).map(state.order.code(at:))
                let grown = max(count - HarborState.repairCount, 0)
                places = (0..<(grown + HarborChapter.buildsEach - 1) / HarborChapter.buildsEach).map { state.order.chapter(place: $0).index }
            }
        }
    }
}
