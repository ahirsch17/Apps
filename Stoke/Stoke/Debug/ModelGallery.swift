#if DEBUG
import RealityKit
import SwiftUI

/// The island's models on plain paper, for checking them by eye and for making the animals' pictures.
struct ModelGallery: View {
    let name: String

    var body: some View { GalleryScene(name: name).ignoresSafeArea() }
}

private struct GalleryScene: UIViewRepresentable {
    let name: String

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.environment.background = .color(UIColor(red: 0.96, green: 0.93, blue: 0.85, alpha: 1))
        if name.hasPrefix("coat") || name.hasPrefix("builds") { view.environment.background = .color(CommandLine.arguments.contains("-demoWhite") ? .white : .black) }
        let anchor = AnchorEntity(world: .zero)
        view.scene.addAnchor(anchor)
        let site = HarborModels.Site(seed: "gallery", ground: { _ in 0 })
        var models: [Entity] = []
        var columns = 4, step: Float = 1
        switch name {
        case "animals":
            columns = 6; step = 0.36
            for round in 0..<HarborAnimal.coats { models += HarborAnimal.Species.allCases.map { HarborModels.animal(.look($0, round: round)) } }
        case let name where name.hasPrefix("coat"):
            // One round on its own, on black or white, for cutting out the pictures (Scripts/animal_pictures.py).
            step = 0.62
            models = HarborAnimal.Species.allCases.map { HarborModels.animal(.look($0, round: Int(name.suffix(1))!)) }
        case let name where name.hasPrefix("builds"):
            // A page of everything you can build (Scripts/build_pictures.py). The names go with the photograph.
            step = 0.62
            let page = HarborPicture.all.dropFirst((Int(name.dropFirst(6)) ?? 0) * 24).prefix(24)
            models = page.map { Self.model($0, site: site) }
            try? JSONEncoder().encode(page.map(\.name)).write(to: URL(fileURLWithPath: "/tmp/stoke-gallery.json"))
        case "towers":
            columns = 3; step = 1.15
            models = HarborDefenses.Kind.allCases.map { HarborModels.defense($0, site: site) } + [HarborModels.stockpile(level: 5)]
        case "people":
            columns = 5; step = 0.24
            models = (0..<15).map { HarborModels.villager($0, child: $0 >= 10) }
        case "features": models = HarborFeature.allCases.prefix(24).map { HarborModels.feature($0, site: site) }
        case "features2": models = HarborFeature.allCases.dropFirst(24).map { HarborModels.feature($0, site: site) }
        default:
            step = 1.3
            let half = HarborWonder.allCases.count / 2
            let some = name == "wonders2" ? Array(HarborWonder.allCases.dropFirst(half)) : Array(HarborWonder.allCases.prefix(half))
            models = some.flatMap { wonder in (1...HarborWonder.parts).map { HarborModels.wonder(wonder, part: $0, site: site) } }
        }
        // The pictures are cut by row, so a short last page keeps all six.
        let rows = name.hasPrefix("builds") ? 6 : (models.count + columns - 1) / columns
        // Laid out on a wall of little shelves, each seen from the same slightly raised angle.
        let tilt = simd_quatf(angle: 0.42, axis: [1, 0, 0]) * simd_quatf(angle: 0.55, axis: [0, 1, 0])
        let rowStep = name == "animals" || name.hasPrefix("coat") || name.hasPrefix("builds") ? step : name.hasPrefix("wonders") ? step * 1.3 : step * 0.95
        for (k, model) in models.enumerated() {
            model.orientation = tilt * model.orientation
            model.position = [(Float(k % columns) - Float(columns - 1) / 2) * step, (Float(rows - 1) / 2 - Float(k / columns)) * rowStep - rowStep * 0.32, 0]
            anchor.addChild(model)
        }
        let sun = IslandEnvironment.sun()
        anchor.addChild(sun)
        let camera = PerspectiveCamera()
        camera.camera.fieldOfViewInDegrees = 12
        let tall = max(Float(rows) * rowStep, Float(columns) * step * 2.17)
        camera.position = [0, 0, tall / 2 / tan(6 * .pi / 180)]
        camera.camera.far = 400
        anchor.addChild(camera)
        return view
    }

    /// Turned and sized so every building fills its cell.
    private static func model(_ picture: HarborPicture, site: HarborModels.Site) -> Entity {
        let model = switch picture {
        case .feature(let feature): HarborModels.feature(feature, site: site)
        case .home(let founder, let level): HarborModels.home(level: level, founder: founder, site: site)
        case .placeHome(let roof, let level): HarborModels.placeHome(roof, level: level, site: site)
        case .boat(let kind): HarborModels.boat(kind)
        case .work(let founder, let kind): HarborModels.project(kind, founder: founder, site: site)
        }
        let holder = Entity()
        holder.addChild(model)
        if case .boat = picture { model.orientation = simd_quatf(angle: .pi / 2, axis: [0, 1, 0]) * model.orientation }
        let box = holder.visualBounds(relativeTo: holder)
        let scale = 0.4 / max(simd_length(SIMD2(box.extents.x, box.extents.z)) * 0.95, box.extents.y * 0.95 + box.extents.z * 0.3, 0.01)
        model.scale *= scale
        model.position = (model.position - [box.center.x, box.min.y, box.center.z]) * scale
        return holder
    }

    func updateUIView(_ view: ARView, context: Context) {}
}
#endif
