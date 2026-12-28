import Foundation

/// What something on the island is called, for when the player taps it.
struct HarborLabel: Equatable {
    let title: String
    let detail: String?
}

extension HarborState {
    /// Nil for things nobody would ask about: walls, empty plots, crates.
    func label(for placement: HarborLayout.Placement) -> HarborLabel? {
        func number(_ prefix: String) -> Int? { placement.id.hasPrefix(prefix) ? Int(placement.id.dropFirst(prefix.count)) : nil }
        func built(_ index: Int?) -> HarborLabel? {
            guard let project = completedProjects.first(where: { $0.index == index }) else { return nil }
            return HarborLabel(title: project.name, detail: placement.closed ? "Boarded up until you move more." : whatItIs(project))
        }
        switch placement.item {
        case .project, .home, .feature:
            return built(number("project-"))
        case .scaffold:
            return HarborLabel(title: currentProject.name, detail: "Being built. \(planksToGo) \(planksToGo == 1 ? "plank" : "planks") to go.")
        case .landmark, .wonder:
            guard let landmark = landmarks.last(where: { HarborLayout.placementID(for: $0) == placement.id }) else { return nil }
            return HarborLabel(title: landmark.name, detail: placement.closed ? "Boarded up until you move more." : landmark.line)
        case .fortress(let level):
            guard level > 0 else { return HarborLabel(title: "Old fortress", detail: "Your points raise it again.") }
            return HarborLabel(title: HarborFortress.levels[min(level, HarborFortress.levels.count) - 1].name, detail: "Your fortress, level \(level).")
        case .ruin:
            guard let repair = number("ruin-") else { return nil }
            return HarborLabel(title: order.project(at: order.position(ofRepair: repair)).name, detail: "In ruins. Waiting to be repaired.")
        case .defense(let kind):
            return HarborLabel(title: kind.name, detail: kind.line)
        case .keepsake(let kind, let level, let look):
            return HarborLabel(title: look > 0 ? kind.name(look: look) : kind.name(level: level), detail: nil)
        case .stockpile:
            return HarborLabel(title: "The village stores", detail: foodLine)
        case .animal(let animal):
            return HarborLabel(title: animal.name.prefix(1).uppercased() + animal.name.dropFirst(), detail: number("animal-").map { $0 < animals.count } == true ? "Lives here now." : "Waiting to move in.")
        case .branch(let branch, let tier):
            return HarborLabel(title: branch.buildName(tier: tier), detail: nil)
        default:
            return nil
        }
    }

    /// The boats, by when they were launched.
    func label(forBoat index: Int) -> HarborLabel? {
        let built = completedProjects.filter(\.isBoat)
        guard built.indices.contains(index) else { return nil }
        return HarborLabel(title: built[index].name, detail: index < economy.fishers ? "\(sailor(of: index)) sails it whenever you move." : "Needs someone to sail it.")
    }

    private func whatItIs(_ project: HarborProject) -> String {
        switch project.kind {
        case .hut: "Home to \(residents(of: project).joined(separator: " and "))."
        // What it does today, not what one more would add.
        case .feature: project.feature.map { "\($0.line) \($0.work.gain($0.work.each))." } ?? ""
        default: project.kind.work.map { "\($0.gain($0.each))." } ?? benefit(of: project)
        }
    }
}
