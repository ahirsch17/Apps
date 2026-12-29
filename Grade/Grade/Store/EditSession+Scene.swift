import CoreImage
import Foundation
import simd
import SwiftUI

/// What a touch on the photo does in the Auto tab.
enum SceneTool: Hashable {
    case pick, circle, add, remove, light, accent, shade

    var hint: String {
        switch self {
        case .pick: return "Tap the main subject"
        case .circle: return "Draw a loop around the subject"
        case .add: return "Paint to add to the subject"
        case .remove: return "Paint to take away from the subject"
        case .light: return "Drag to where the light comes from"
        case .accent: return "Paint what should stand out"
        case .shade: return "Paint what should stand out less"
        }
    }

    var part: ScenePart {
        switch self {
        case .pick, .circle, .add, .remove: return .subject
        case .light: return .glow
        case .accent: return .accent
        case .shade: return .shade
        }
    }

    var isSubject: Bool { part == .subject }
}

extension EditSession {
    var scene: SceneEdit? { edit.scene }

    private var photoName: String { item.url.lastPathComponent }

    /// The first visit to Auto on an untouched photo edits it straight away.
    func openAuto() {
        if let scene = edit.scene {
            if let read = SceneMapStore.shared.scene(for: scene.photo) {
                sceneSummary = read.summary(scene.kind)
            } else if !readingScene {
                // The scene map went missing, so it's worked out again and the user's choices are kept.
                readingScene = true
                let name = scene.photo, proxy = item.proxy, kind = scene.kind
                Task { [weak self] in
                    let summary = await Task.detached(priority: .userInitiated) { () -> String? in
                        guard let map = SceneReader.read(proxy) else { return nil }
                        let read = SceneRead(map)
                        SceneMapStore.shared.save(read, for: name)
                        return read.summary(kind)
                    }.value
                    guard let self else { return }
                    self.readingScene = false
                    if let summary {
                        self.sceneSummary = summary
                        self.rerenderScene()
                    }
                }
            }
        }
        guard !sceneOffered else { return }
        sceneOffered = true
        if !edit.isEdited { startScene() }
    }

    func startScene() {
        guard item.kind == .photo, !readingScene else { return }
        readingScene = true
        let name = photoName, proxy = item.proxy
        Task { [weak self] in
            let found = await Task.detached(priority: .userInitiated) { () -> (SceneRead, SubjectKind, SIMD2<Float>)? in
                let read: SceneRead
                if let saved = SceneMapStore.shared.scene(for: name) {
                    read = saved
                } else if let map = SceneReader.read(proxy) {
                    read = SceneRead(map)
                    SceneMapStore.shared.save(read, for: name)
                } else {
                    return nil
                }
                let guess = read.guess
                return (read, guess.kind, guess.light)
            }.value
            guard let self else { return }
            self.readingScene = false
            guard let found else {
                self.toast = "Couldn't read this photo"
                return
            }
            self.sceneSummary = found.0.summary(found.1)
            self.edit.scene = SceneEdit(photo: name, kind: found.1, light: found.2)
        }
    }

    func changeScene(_ change: (inout SceneEdit) -> Void) {
        guard var scene = edit.scene else { return }
        change(&scene)
        edit.scene = scene
    }

    func setKind(_ kind: SubjectKind) {
        changeScene { $0.kind = kind }
        if let read = SceneMapStore.shared.scene(for: photoName) { sceneSummary = read.summary(kind) }
    }

    func sceneBinding<T>(_ path: WritableKeyPath<SceneEdit, T>, _ fallback: T) -> Binding<T> {
        Binding(get: { self.edit.scene?[keyPath: path] ?? fallback }, set: { v in self.changeScene { $0[keyPath: path] = v } })
    }

    func amountBinding(_ part: ScenePart) -> Binding<Float> {
        Binding(get: { self.edit.scene?.amount(part) ?? 1 }, set: { v in self.changeScene { $0.setAmount(part, v) } })
    }

    func stopScene() {
        sceneTool = nil
        showParts = false
        edit.scene = nil
    }

    // MARK: Touching the photo

    func sceneTouch(_ point: SIMD2<Float>, imageWidthOnScreen: CGFloat) {
        guard let tool = sceneTool else { return }
        switch tool {
        case .pick:
            return
        case .light:
            changeScene { $0.light = point }
        case .circle, .add, .remove, .accent, .shade:
            if draft == nil {
                let radius = Float(40 / max(imageWidthOnScreen, 1)) / 2
                draft = MaskStroke(kind: tool == .circle ? .lasso : .brush, erase: tool == .remove, radius: radius, points: [point])
            } else {
                extendStroke(to: point)
            }
        }
    }

    func sceneRelease(at point: SIMD2<Float>) {
        guard let tool = sceneTool else { return }
        let stroke = draft
        draft = nil
        switch tool {
        case .pick:
            changeScene { $0.focus = [.tap(point)] }
        case .light:
            break
        case .circle:
            if let stroke, stroke.points.count > 6 { changeScene { $0.focus = [.loop(stroke.points)] } }
        case .add, .remove:
            if let stroke { changeScene { $0.focus.append(.paint(stroke)) } }
        case .accent:
            if let stroke { changeScene { $0.accent.append(stroke) } }
        case .shade:
            if let stroke { changeScene { $0.shade.append(stroke) } }
        }
    }

    func clearSceneTool() {
        switch sceneTool?.part {
        case .subject: changeScene { $0.focus = [] }
        case .accent: changeScene { $0.accent = [] }
        case .shade: changeScene { $0.shade = [] }
        default: break
        }
    }
}

extension ScenePlan {
    /// Tints the parts of the photo being edited, so it's clear what Grade sees.
    func overlay(on image: CIImage, only: ScenePart?) -> CIImage {
        var out = image
        let order: [ScenePart] = only.map { [$0] } ?? [.sky, .water, .greenery, .path, .foreground, .accent, .shade, .subject]
        for part in order {
            guard let grid = parts[part] else { continue }
            let c = part.color
            let tint = CIImage(color: CIColor(red: CGFloat(c.x), green: CGFloat(c.y), blue: CGFloat(c.z))).cropped(to: image.extent)
            let amount: Float = only != nil ? 0.45 : (part == .subject ? 0.5 : 0.28)
            let shown: Float = part == .sky ? 2 : 1
            let mask = ScenePlan.mask(grid.map { min(1, $0 * shown) * amount }, guide: image, soft: true)
            out = GradePipeline.blend(tint, over: out, mask: mask)
        }
        if only == .subject {
            let dimmed = GradePipeline.blend(out, over: GradePipeline.apply(LUTCache.shared.dim, to: image), mask:
                ScenePlan.mask(subject.map { 0.35 + 0.65 * $0 }, guide: image, soft: true))
            // An outline stays visible whatever color the subject is.
            let solid = subject.blurred(1).map { $0 > 0.4 ? 1 : 0 }
            let edge = solid.dilated(1).zip(solid) { max(0, $0 - $1) }.map { min(1, $0 * 2) }
            let line = CIImage(color: CIColor(red: 1, green: 1, blue: 1)).cropped(to: image.extent)
            return GradePipeline.blend(line, over: dimmed, mask: ScenePlan.mask(edge.map { $0 * 0.85 }, guide: image, soft: true))
        }
        return out
    }
}
