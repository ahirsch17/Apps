import RealityKit
import XCTest
@testable import Stoke

@MainActor
final class AnimalSizeTests: XCTestCase {
    func testAnimalsAreTheRightSizeNextToPeople() {
        let person = (0..<4).map { HarborModels.villager($0).visualBounds(relativeTo: nil).extents.y }.min()!
        let big: Set<HarborAnimal.Species> = [.cow, .donkey, .deer, .bear]
        let small: Set<HarborAnimal.Species> = [.squirrel, .rabbit, .duckling, .hedgehog, .cat, .owl, .frog, .turtle]
        for species in HarborAnimal.Species.allCases {
            for round in 0..<HarborAnimal.coats {
                let height = HarborModels.animal(.look(species, round: round), onIsland: true).visualBounds(relativeTo: nil).extents.y
                XCTAssertGreaterThan(height, person * 0.12, "\(species) is too small to see.")
                XCTAssertLessThan(height, person * (small.contains(species) ? 0.5 : big.contains(species) ? 1.35 : 0.95), "\(species)")
            }
        }
    }
}
