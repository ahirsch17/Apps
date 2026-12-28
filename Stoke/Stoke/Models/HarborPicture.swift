import Foundation

/// A picture of something the player can build, cut from its model by `Scripts/build_pictures.py`.
enum HarborPicture: Equatable {
    case feature(HarborFeature)
    case home(HarborFounder, level: Int, roof: HarborChapter.Roof?)
    case boat(HarborProject.Kind)
    case work(HarborFounder, HarborProject.Kind)

    var name: String {
        switch self {
        case .feature(let feature): "build-\(feature.rawValue)"
        case .home(let founder, let level, let roof): "build-home-\(founder.rawValue)-\(level)-\(roof.map { "\($0)" } ?? "plain")"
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
            for level in 1...HarborState.maxHomeLevel {
                all.append(.home(founder, level: level, roof: nil))
                all += HarborChapter.all.map { .home(founder, level: level, roof: $0.roof) }
            }
        }
        return all
    }()
}

extension HarborBuildOrder {
    func picture(of project: HarborProject) -> HarborPicture {
        let founder = founder ?? .fisher
        func roof(_ home: HarborProject) -> HarborChapter.Roof? { home.chapter.map { HarborChapter.all[$0].roof } }
        switch project.kind {
        case .feature: return .feature(project.feature ?? .appleTrees)
        case .hut: return .home(founder, level: 1, roof: roof(project))
        case .homeUpgrade: return .home(founder, level: project.level, roof: project.upgrades.flatMap { roof(self.project(at: $0)) })
        case .rowboat, .fishingBoat, .sailboat: return .boat(project.kind)
        default:
            // Someone without a founder has a mix of everyone's workshops.
            let owner = ([founder] + HarborFounder.allCases).first { who in HarborState.plan(for: who).contains { $0.0 == project.kind } }
            return .work(owner ?? founder, project.kind)
        }
    }
}
