import Foundation

/// A picture of something the player can build, cut from its model by `Scripts/build_pictures.py`.
enum HarborPicture: Equatable {
    case feature(HarborFeature)
    case home(HarborFounder, level: Int)
    /// One of the twelve places' own homes, the same for every founder.
    case placeHome(HarborChapter.Roof, level: Int)
    case boat(HarborProject.Kind)
    case work(HarborFounder, HarborProject.Kind)

    var name: String {
        switch self {
        case .feature(let feature): "build-\(feature.rawValue)"
        case .home(let founder, let level): "build-home-\(founder.rawValue)-\(level)"
        case .placeHome(let roof, let level): "build-home-\(roof)-\(level)"
        case .boat(let kind): "build-\(kind.rawValue)"
        case .work(let founder, let kind): "build-\(founder.rawValue)-\(kind.rawValue)"
        }
    }

    static let boats: [HarborProject.Kind] = [.rowboat, .fishingBoat, .sailboat]

    /// Every one there is, in the order they're photographed.
    static let all: [HarborPicture] = {
        var all = HarborFeature.allCases.map(HarborPicture.feature) + boats.map(HarborPicture.boat)
        for founder in HarborFounder.allCases {
            for kind in HarborState.plan(for: founder).map(\.0) where kind != .hut && !boats.contains(kind) { all.append(.work(founder, kind)) }
            all += (1...HarborState.maxHomeLevel).map { .home(founder, level: $0) }
        }
        for place in HarborChapter.all { all += (1...HarborState.maxHomeLevel).map { .placeHome(place.roof, level: $0) } }
        return all
    }()
}

extension HarborBuildOrder {
    func picture(of project: HarborProject) -> HarborPicture {
        let founder = founder ?? .fisher
        func house(_ home: HarborProject, level: Int) -> HarborPicture {
            home.chapter.map { .placeHome(HarborChapter.all[$0].roof, level: level) } ?? .home(founder, level: level)
        }
        switch project.kind {
        case .feature: return .feature(project.feature ?? .appleTrees)
        case .hut: return house(project, level: 1)
        case .homeUpgrade: return house(project.upgrades.map { self.project(at: $0) } ?? project, level: project.level)
        case .rowboat, .fishingBoat, .sailboat: return .boat(project.kind)
        default:
            // Someone without a founder has a mix of everyone's workshops.
            let owner = ([founder] + HarborFounder.allCases).first { who in HarborState.plan(for: who).contains { $0.0 == project.kind } }
            return .work(owner ?? founder, project.kind)
        }
    }
}
