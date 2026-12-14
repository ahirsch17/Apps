import Foundation

// MARK: - What you can put in your home

/// A piece of furniture or fitting. Each one earns its place: a real benefit in the learning loop, not just decoration.
struct HomeUpgrade: Identifiable, Equatable {
    enum Perk: Equatable {
        /// Opens the Library in your home.
        case library
        /// Extra money on every first clear.
        case studyBonus(Int)
        /// One more heart in conversations.
        case patience
        /// A missed day does not break the streak.
        case restDay
        /// Percent more XP from warm-ups.
        case warmupBoost(Int)
        /// More money per connection on every first clear.
        case visitors(Int)
        /// More XP from daily reading.
        case readingBoost(Int)
        /// Pure comfort.
        case cozy
    }

    let id: String
    let title: String
    let symbol: String
    let cost: Int
    let minTier: HomeTier
    let perk: Perk
    let benefit: String
    /// Contribution to the room's comfort meter.
    let comfort: Int
}

struct HomePaint: Identifiable, Equatable {
    let id: String
    let title: String
    let cost: Int
}

enum HomeCatalog {
    static let upgrades: [HomeUpgrade] = [
        HomeUpgrade(
            id: "unpack", title: "Unpack the box", symbol: "shippingbox.fill", cost: 0, minTier: .rentedRoom,
            perk: .cozy,
            benefit: "Your things come out of the box. It starts to look like someone lives here.",
            comfort: 4
        ),
        HomeUpgrade(
            id: "bulb", title: "Fix the light", symbol: "lightbulb.fill", cost: 10, minTier: .rentedRoom,
            perk: .cozy,
            benefit: "A shade over the bare bulb. Warm light at night.",
            comfort: 4
        ),
        HomeUpgrade(
            id: "walls", title: "Paint the walls", symbol: "paintbrush.fill", cost: 15, minTier: .rentedRoom,
            perk: .cozy,
            benefit: "Fresh paint over the stains. Pick more colors later.",
            comfort: 6
        ),
        HomeUpgrade(
            id: "shelf", title: "Bookshelf", symbol: "books.vertical.fill", cost: 40, minTier: .rentedRoom,
            perk: .library,
            benefit: "Opens your Library. Every line you have learned sits on the shelf, and reading once a day pays XP.",
            comfort: 12
        ),
        HomeUpgrade(
            id: "desk", title: "Study desk", symbol: "lamp.desk.fill", cost: 60, minTier: .rentedRoom,
            perk: .studyBonus(4),
            benefit: "+€4 on every first chapter clear. A good place to be serious.",
            comfort: 10
        ),
        HomeUpgrade(
            id: "kettle", title: "Tea corner", symbol: "cup.and.saucer.fill", cost: 50, minTier: .rentedRoom,
            perk: .patience,
            benefit: "You arrive calm. Your guide gets one more heart of patience in every conversation.",
            comfort: 10
        ),
        HomeUpgrade(
            id: "radio", title: "Old radio", symbol: "radio.fill", cost: 45, minTier: .rentedRoom,
            perk: .warmupBoost(50),
            benefit: "Warm-ups pay 50% more XP. Music in the background makes the games stick.",
            comfort: 6
        ),
        HomeUpgrade(
            id: "bed", title: "A proper bed", symbol: "bed.double.fill", cost: 80, minTier: .rentedRoom,
            perk: .restDay,
            benefit: "Rest day: one missed day will not break your streak.",
            comfort: 16
        ),
        HomeUpgrade(
            id: "plant", title: "Plants", symbol: "leaf.fill", cost: 25, minTier: .rentedRoom,
            perk: .cozy,
            benefit: "The room feels alive. Comfort goes up.",
            comfort: 8
        ),
        HomeUpgrade(
            id: "rug", title: "Woven rug", symbol: "square.grid.3x3.fill", cost: 35, minTier: .rentedRoom,
            perk: .cozy,
            benefit: "Warm underfoot. Comfort goes up.",
            comfort: 8
        ),
        HomeUpgrade(
            id: "art", title: "Wall art", symbol: "photo.artframe", cost: 55, minTier: .rentedRoom,
            perk: .cozy,
            benefit: "A print from the market. Comfort goes up.",
            comfort: 8
        ),
        HomeUpgrade(
            id: "sofa", title: "Guest sofa", symbol: "sofa.fill", cost: 120, minTier: .studio,
            perk: .visitors(2),
            benefit: "Friends drop by: +€2 per connection on every first clear.",
            comfort: 14
        ),
        HomeUpgrade(
            id: "garden", title: "Reading garden", symbol: "tree.fill", cost: 150, minTier: .flat,
            perk: .readingBoost(8),
            benefit: "Fresh air helps. Daily reading in the Library pays +8 more XP.",
            comfort: 8
        )
    ]

    static let paints: [HomePaint] = [
        HomePaint(id: "plaster", title: "Plaster", cost: 0),
        HomePaint(id: "sage", title: "Sage", cost: 15),
        HomePaint(id: "terracotta", title: "Terracotta", cost: 15),
        HomePaint(id: "sea", title: "Sea blue", cost: 15),
        HomePaint(id: "butter", title: "Butter", cost: 15)
    ]

    static func upgrade(_ id: String) -> HomeUpgrade? { upgrades.first { $0.id == id } }

    static var maxComfort: Int { upgrades.reduce(0) { $0 + $1.comfort } }
}

// MARK: - What your home does for you

struct HomePerks: Equatable {
    var hasLibrary = false
    var studyBonus = 0
    var extraRapport = 0
    var streakGrace = 0
    var warmupBoostPercent = 0
    var visitorBonusPerContact = 0
    var readingXP = 10

    var maxRapport: Int { SceneSessionState.startingRapport + extraRapport }
}

extension LifeState {
    func owns(_ id: String) -> Bool { upgrades.contains(id) }

    func ownsPaint(_ id: String) -> Bool { id == "plaster" || upgrades.contains("paint.\(id)") }

    var activePaint: String { paint.isEmpty || !ownsPaint(paint) ? "plaster" : paint }

    var perks: HomePerks {
        var out = HomePerks()
        for id in upgrades {
            guard let item = HomeCatalog.upgrade(id) else { continue }
            switch item.perk {
            case .library: out.hasLibrary = true
            case .studyBonus(let n): out.studyBonus += n
            case .patience: out.extraRapport += 1
            case .restDay: out.streakGrace += 1
            case .warmupBoost(let p): out.warmupBoostPercent += p
            case .visitors(let n): out.visitorBonusPerContact += n
            case .readingBoost(let n): out.readingXP += n
            case .cozy: break
            }
        }
        return out
    }

    /// 0...1 of every comfort point in the catalog.
    var comfort: Double {
        let total = HomeCatalog.maxComfort
        guard total > 0 else { return 0 }
        let have = upgrades.compactMap { HomeCatalog.upgrade($0)?.comfort }.reduce(0, +)
        return min(1, Double(have) / Double(total))
    }

    /// The fix-up list for this home, in order.
    var fixItems: [HomeUpgrade] { homeTier.fixList.compactMap(HomeCatalog.upgrade) }

    var fixedCount: Int { fixItems.filter { owns($0.id) }.count }

    /// Everything on this home's list is done, so you can move up.
    var fixedUp: Bool { fixedCount == fixItems.count }

    /// Behind on rent: the lights are off and nothing can be bought until it's paid.
    var behindOnRent: Bool { money < 0 }

    /// The next thing to do for this home: the cheapest unfinished fix, then the cheapest extra.
    func nextGoal() -> HomeUpgrade? {
        if let fix = fixItems.filter({ !owns($0.id) }).min(by: { $0.cost < $1.cost }) { return fix }
        return HomeCatalog.upgrades
            .filter { !owns($0.id) && $0.minTier <= homeTier }
            .min { $0.cost < $1.cost }
    }
}

// MARK: - Spending money at home

@MainActor
extension SettingsStore {
    enum PurchaseResult: Equatable { case bought, tooPoor, locked, alreadyOwned }

    @discardableResult
    func buyUpgrade(_ item: HomeUpgrade) -> PurchaseResult {
        guard !life.owns(item.id) else { return .alreadyOwned }
        guard item.minTier <= life.homeTier else { return .locked }
        guard life.money >= item.cost else { return .tooPoor }
        var next = life
        next.money -= item.cost
        next.upgrades.append(item.id)
        if item.id == "walls", next.paint.isEmpty {
            next.upgrades.append("paint.butter")
            next.paint = "butter"
        }
        life = next
        return .bought
    }

    var moneyLabel: String { Self.euros(life.money) }

    static func euros(_ amount: Int) -> String { amount < 0 ? "−\(Money.label(-amount))" : "\(Money.label(amount))" }

    /// Days until the landlord comes for rent. Nil in a home with no rent.
    var daysUntilRent: Int? {
        guard life.homeTier.rent > 0, let due = Self.dayFormatter.date(from: life.rentDue) else { return nil }
        let cal = Calendar.current
        return max(0, cal.dateComponents([.day], from: cal.startOfDay(for: Date()), to: due).day ?? 0)
    }

    /// Takes any rent that is due. The first week is free. At most two weeks are charged at once, so a long break doesn't bury you.
    func settleRent() {
        let rent = life.homeTier.rent
        // Once every paid shift is done there's no way to earn, so the landlord stops knocking.
        guard rent > 0, currentTopic != nil else { return }
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var next = life
        guard let due = Self.dayFormatter.date(from: next.rentDue) else {
            next.rentDue = Self.dayFormatter.string(from: cal.date(byAdding: .day, value: 7, to: today) ?? today)
            life = next
            return
        }
        var cursor = due
        var weeks = 0
        while cursor <= today {
            if weeks < 2 {
                next.money -= rent
                next.rentNotice += rent
            }
            weeks += 1
            cursor = cal.date(byAdding: .day, value: 7, to: cursor) ?? today.addingTimeInterval(7 * 86_400)
        }
        guard weeks > 0 else { return }
        next.rentDue = Self.dayFormatter.string(from: cursor)
        life = next
    }

    func clearRentNotice() {
        guard life.rentNotice != 0 else { return }
        life.rentNotice = 0
    }

    @discardableResult
    func choosePaint(_ paint: HomePaint) -> PurchaseResult {
        var next = life
        if !next.ownsPaint(paint.id) {
            guard next.money >= paint.cost else { return .tooPoor }
            next.money -= paint.cost
            next.upgrades.append("paint.\(paint.id)")
        }
        next.paint = paint.id
        life = next
        return .bought
    }

    /// True when this day's reading has not been claimed yet.
    var canReadToday: Bool { life.perks.hasLibrary && life.lastReadDay != todayKey }

    /// Pays the daily reading XP. Returns the XP paid, or nil when already claimed or there is no library.
    @discardableResult
    func claimDailyReading() -> Int? {
        guard canReadToday else { return nil }
        let paid = life.perks.readingXP
        var next = life
        next.lastReadDay = todayKey
        life = next
        xp += paid
        return paid
    }

    /// Topics the learner has started or finished, newest first, as books for the shelf.
    var libraryTopics: [PathTopic] {
        SpeakPath.topics(for: language).filter { topic in
            passedScenes.contains(topic.id) || topic.phrases.contains { reps(for: $0.id) > 0 }
        }
    }
}
