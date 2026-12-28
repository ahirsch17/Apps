import Foundation

/// The people of the island have names, and the island has a story that goes on after the camp. All of it is worked
/// out from what's standing, so nothing new is saved.
enum HarborFolk {
    static let names = [
        "Mara", "Finn", "Rosa", "Theo", "Nell", "Otis", "June", "Bram", "Iris", "Cal", "Wren", "Hugo",
        "Ada", "Milo", "Pearl", "Jasper", "Lottie", "Ezra", "Cora", "Silas", "Mae", "Rory", "Tess", "Arlo",
        "Ivy", "Ned", "Clara", "Gus", "Hazel", "Pip", "Edie", "Rowan", "Bea", "Lark", "Nina", "Sol",
        "Olive", "Kit", "Daisy", "Remy", "Vera", "Tom", "Esme", "Jules", "Poppy", "Abe", "Lena", "Max",
    ]

    /// The same person keeps the same name for as long as the island stands.
    static func name(_ index: Int) -> String {
        let i = max(index, 0), round = i / names.count
        let base = names[i % names.count]
        guard round > 0 else { return base }
        let initials = Array("ABCDEFGHJKLMNPRSTW")
        return "\(base) \(initials[(round - 1 + i) % initials.count])."
    }

    /// The first castaway, who tells the story.
    static var founder: String { name(0) }
}

extension HarborGoods {
    var name: String {
        switch self {
        case .fish: "fish"
        case .planks: "planks"
        case .apples: "apples"
        case .honey: "honey"
        case .wheat: "wheat"
        case .hay: "hay"
        case .jars: "jars"
        case .grapes: "grapes"
        case .barrel: "a barrel"
        case .cloth: "cloth"
        case .bread: "bread"
        case .flowers: "flowers"
        case .milk: "milk"
        case .stone: "stone"
        case .lobsters: "lobsters"
        }
    }
}

extension HarborChapter {
    /// Why the village is building here.
    var story: String {
        switch roof {
        case .red: "The old apple trees are still alive under the brambles. Bring them back and the whole village eats sweeter."
        case .gold: "There's good soil up the hill. A farm there means bread for every table."
        case .blue: "The village needs makers. Give them a lane of forges, kilns and looms."
        case .green: "There are children on the island now. They need somewhere to learn and play."
        case .pink: "Steam rises from the rocks. A warm soak would do the crews good."
        case .slate: "Wild vines climb the south slope. Tame them and the cellars fill."
        case .orange: "Everyone's worked hard. It's time the island had a fair of its own."
        case .night: "From the top of the hill you can see every star, and every fin."
        case .sea: "The old harbor walls still stand under the weed. Let's bring the port back to life."
        case .rose: "The gardens have gone to seed. Bring back the roses."
        case .brown: "Horses would carry twice what people can. Build them a home."
        case .lavender: "The village has stories to tell now. Give them a stage."
        }
    }
}

/// One page of the island's story, for Home.
struct HarborStory: Equatable {
    let chapter: String
    let title: String
    let line: String
    /// Who's speaking.
    let speaker: String
}

extension HarborState {
    /// The two people who live in a home.
    func residents(of home: HarborProject) -> [String] {
        let homes = completedProjects.filter(\.isHome)
        guard let n = homes.firstIndex(where: { $0.index == home.index }) else { return [] }
        // The first two are the founders, whether they came together or one followed on the raft.
        let first = Self.villagersAtStart + 2 * n
        return [HarborFolk.name(first), HarborFolk.name(first + 1)]
    }

    /// Fishers are named from the end of the village, so they aren't also walking the streets.
    func sailor(of index: Int) -> String { HarborFolk.name(max(villagers - 1 - index, 0)) }

    /// The newest people to arrive.
    var newestFolk: [String] {
        (max(villagers - 2, 0)..<max(villagers, 0)).map(HarborFolk.name)
    }

    /// Who someone ashore is and what they're up to.
    func label(forWorker index: Int, _ worker: HarborWorker) -> HarborLabel {
        let name = HarborFolk.name(index)
        let doing: String
        if isCampStage {
            doing = "The only one here, for now."
        } else if let cargo = worker.cargo {
            doing = worker.role == .trader ? "Bringing \(cargo.name) up from the pier." : "Carrying \(cargo.name) to the square."
        } else if let role = worker.role {
            doing = switch role {
            case .builder: "Hard at work: \(currentProject.name.lowercased())."
            case .trader: "Waiting for spare fish to trade."
            case .smoker: "Smoking the catch."
            case .lookout: "Watching the water for fins."
            case .fisher: "Out on the boats."
            }
        } else if let task = worker.task {
            doing = switch task {
            case .dig: "Tending the village's food."
            case .sweep: "Minding the stores."
            case .watch: "On watch."
            case .cheer: "Having a good time."
            }
        } else {
            doing = worker.isChild ? "Playing in the streets." : "Out for a stroll."
        }
        return HarborLabel(title: name, detail: doing)
    }

    var story: HarborStory {
        let who = HarborFolk.founder
        if isCampStage, let camp {
            let line = switch camp.nextStep {
            case .campfire: "I washed up here with nothing. Help me get a fire going before dark."
            case .salvage: "That fire feels good. Now let's pull what we can from the wreck."
            case .leanTo: "We've got timber. I could use a roof tonight."
            case .fishingSpot: "A roof! Now I need something to eat."
            default: "Camp's made. One good push and the raft can sail for help."
            }
            return HarborStory(chapter: "Chapter 1", title: "Washed ashore", line: line, speaker: who)
        }
        if economy.closed > 0 {
            return HarborStory(chapter: "Hard times", title: "The stores ran dry", line: "Some of our workshops are boarded up. A little effort and we'll open them again.", speaker: who)
        }
        if sharks > 0 {
            return HarborStory(chapter: "Trouble in the bay", title: "Fins off the shore", line: "The sharks are back. Meet this week's goal and we'll drive them off together.", speaker: who)
        }
        guard let here = chapter else {
            let left = max(Self.repairCount - repairs, 0)
            return HarborStory(chapter: "Chapter 2", title: "Mend the old village",
                               line: "This village was grand once. \(left) \(left == 1 ? "repair" : "repairs") left and it's ours again.", speaker: who)
        }
        let number = (currentProject.index - Self.repairCount) / HarborChapter.buildsEach + 3
        let speaker = HarborFolk.name(number % max(villagers, 1))
        let line = here.step >= HarborChapter.buildsEach - 3
            ? "\(here.chapter.name) is nearly finished. \(HarborChapter.buildsEach - here.step) more and we open somewhere new."
            : here.chapter.story
        return HarborStory(chapter: "Chapter \(number)", title: here.chapter.name, line: line, speaker: speaker)
    }

    /// The next few things after what's going up now, so there's always something to look forward to.
    func upcoming(_ count: Int = 3) -> [HarborProject] {
        guard !isCampStage else { return [] }
        return (1...max(count, 1)).map { order.project(at: currentProject.index + $0) }
    }
}

/// Active days in a row. One rest day between them doesn't break it, because bodies need rest.
struct DayStreak: Equatable {
    var days = 0
    var doneToday = false
    /// Yesterday was a rest day, so today keeps it going.
    var needsToday = false

    static func count(activeDays: Set<Int>, today: Date, calendar: Calendar = .current) -> DayStreak {
        func key(_ back: Int) -> Int? { calendar.date(byAdding: .day, value: -back, to: today).map { HarborWeek.key(for: $0, calendar: calendar) } }
        func active(_ back: Int) -> Bool { key(back).map(activeDays.contains) ?? false }
        var streak = DayStreak(doneToday: active(0))
        var back = streak.doneToday ? 0 : 1
        if !streak.doneToday, !active(1) {
            guard active(2) else { return streak }
            back = 2
            streak.needsToday = true
        }
        while active(back), streak.days < activeDays.count {
            streak.days += 1
            if active(back + 1) { back += 1 } else if active(back + 2) { back += 2 } else { break }
        }
        return streak
    }

    var line: String {
        switch days {
        case 0: return "\(Int(HarborAnimal.pointsToStay)) points today starts a streak."
        default:
            if doneToday { return "Day streak. Today's done, see you tomorrow." }
            if needsToday { return "Day streak. Move today to keep it going." }
            return "Day streak. A rest day won't break it."
        }
    }
}
