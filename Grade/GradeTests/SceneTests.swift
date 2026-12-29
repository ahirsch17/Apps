import CoreImage
import UIKit
import XCTest
@testable import Grade

final class SceneTests: XCTestCase {
    private static let sample = UIImage(named: "sample")!.cgImage!
    private static let read = SceneRead(SceneReader.read(sample)!)

    func testReadsTheSamplePhoto() {
        let read = Self.read
        XCTAssertTrue(read.map.hasDepth)
        XCTAssertTrue(read.map.hasGroups)
        XCTAssertGreaterThan(read.share(.sky), 0.1)
        XCTAssertGreaterThan(read.share(.person), 0.02)
        XCTAssertGreaterThan(read.share(.water), 0.03)
        // Sky is far away and the steps close by.
        XCTAssertLessThan(read.depth.value(at: SIMD2(0.5, 0.1)), read.depth.value(at: SIMD2(0.5, 0.95)))
        XCTAssertEqual(read.guess.kind, .person)
    }

    func testCinemaLookKeepsSkinWarmAndPushesBluesTeal() throws {
        let look = try XCTUnwrap(BuiltInLooks.all.first { $0.id == "builtin.cinema" })
        guard case .recipe(let recipe) = look.source else { return XCTFail("Cinema is a recipe") }
        let skin = recipe.apply(RGB(0.78, 0.58, 0.46))
        XCTAssertGreaterThan(skin.x, skin.z)
        let water = recipe.apply(RGB(0.18, 0.42, 0.62))
        XCTAssertGreaterThan(water.y, water.x)
        XCTAssertGreaterThan(water.z, water.x)
        let grass = recipe.apply(RGB(0.28, 0.48, 0.18))
        let before = ColorMath.rgbToHSV(RGB(0.28, 0.48, 0.18))
        let after = ColorMath.rgbToHSV(grass)
        XCTAssertLessThan(after.h, before.h)
    }

    func testDepthStaysTheRightWayRound() throws {
        let turned = GradePipeline.normalized(CIImage(cgImage: Self.sample).oriented(.left))
        let read = SceneRead(try XCTUnwrap(SceneReader.read(XCTUnwrap(GradePipeline.cgImage(turned)))))
        // Turned left, the photo's bottom is on the right.
        XCTAssertGreaterThan(read.depth.value(at: SIMD2(0.95, 0.5)), read.depth.value(at: SIMD2(0.1, 0.5)))
        let up = GradePipeline.normalized(CIImage(cgImage: Self.sample).oriented(.down))
        let flipped = SceneRead(try XCTUnwrap(SceneReader.read(XCTUnwrap(GradePipeline.cgImage(up)))))
        XCTAssertGreaterThan(flipped.depth.value(at: SIMD2(0.5, 0.05)), flipped.depth.value(at: SIMD2(0.5, 0.9)))
    }

    func testStrokeRasterIsUpright() {
        let grid = Self.read.raster([MaskStroke(kind: .brush, erase: false, radius: 0.05, points: [SIMD2(0.2, 0.1)])])
        XCTAssertGreaterThan(grid.value(at: SIMD2(0.2, 0.1)), 0.9)
        XCTAssertEqual(grid.value(at: SIMD2(0.2, 0.9)), 0)
    }

    func testEveryKindAndMoodRenders() {
        let source = GradePipeline.downscale(CIImage(cgImage: Self.sample), maxDimension: 300)
        for kind in SubjectKind.allCases {
            for mood in SceneMood.allCases {
                var edit = SceneEdit(photo: "x", kind: kind, light: SIMD2(0.8, 0.2))
                edit.mood = mood
                edit.accent = [MaskStroke(kind: .brush, erase: false, radius: 0.08, points: [SIMD2(0.3, 0.8), SIMD2(0.5, 0.9)])]
                edit.shade = [MaskStroke(kind: .brush, erase: false, radius: 0.08, points: [SIMD2(0.1, 0.4)])]
                edit.setAmount(.sky, 1.5)
                let out = Self.read.plan(edit).render(source)
                XCTAssertEqual(out.extent, source.extent)
                XCTAssertNotNil(GradePipeline.cgImage(out))
            }
        }
    }

    func testTappedFocusMovesTheSubject() {
        var edit = SceneEdit(photo: "x", kind: .thing, light: SIMD2(0.8, 0.2))
        edit.focus = [.tap(SIMD2(0.85, 0.95))]
        let mask = Self.read.subject(for: edit)
        XCTAssertGreaterThan(mask.value(at: SIMD2(0.85, 0.95)), 0.4)
    }

    func testTappingFlowersLeavesTheSkyOut() {
        var edit = SceneEdit(photo: "x", kind: .thing, light: SIMD2(0.8, 0.2))
        edit.focus = [.tap(SIMD2(0.8, 0.43))]
        let mask = Self.read.subject(for: edit)
        let info = Self.read.measure(mask)
        // Pink bougainvillea rather than blue sky.
        XCTAssertGreaterThan(info.color.x, info.color.z)
        XCTAssertEqual(mask.value(at: SIMD2(0.5, 0.15)), 0)
    }

    func testStrengthReusesThePlan() throws {
        let name = "strength-test.jpg"
        SceneMapStore.shared.keep(Self.read, for: name)
        defer { SceneMapStore.shared.remove(name) }
        var edit = SceneEdit(photo: name, kind: .person, light: SIMD2(0.8, 0.2))
        _ = ScenePlanCache.shared.plan(edit)
        edit.strength = 0.4
        XCTAssertEqual(try XCTUnwrap(ScenePlanCache.shared.plan(edit)).strength, 0.4)
    }

    func testOldEditsStillOpenAndSceneRoundTrips() throws {
        var edit = EditState()
        edit.strength = 0.5
        let old = try JSONEncoder().encode(edit)
        XCTAssertNil(try JSONDecoder().decode(EditState.self, from: old).scene)
        edit.scene = SceneEdit(photo: "a.jpg", kind: .scenery, light: SIMD2(0.2, 0.3))
        edit.scene?.focus = [.tap(SIMD2(0.1, 0.2)), .loop([SIMD2(0, 0), SIMD2(1, 0), SIMD2(1, 1)])]
        XCTAssertEqual(try JSONDecoder().decode(EditState.self, from: JSONEncoder().encode(edit)), edit)
        XCTAssertNil(edit.transferable().scene)
        XCTAssertTrue(edit.isEdited)
    }

    func testNeutralToneLeavesColorsAlone() {
        let c = RGB(0.3, 0.5, 0.7)
        let out = LocalTone().apply(c)
        XCTAssertEqual(out.x, c.x, accuracy: 0.002)
        XCTAssertEqual(out.z, c.z, accuracy: 0.002)
    }
}
