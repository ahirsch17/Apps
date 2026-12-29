import SwiftUI

/// Edits the photo part by part. The user only says what's in it and where the light is.
struct AutoPanel: View {
    @Bindable var session: EditSession
    @State private var adjusting = false

    var body: some View {
        Group {
            if session.readingScene {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Looking at what's in this photo").font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let scene = session.edit.scene {
                if let tool = session.sceneTool {
                    tools(tool, scene)
                } else if adjusting {
                    fineTune(scene)
                } else {
                    main(scene)
                }
            } else {
                VStack(spacing: 12) {
                    Text("Grade finds the subject, sky and light, and edits each part on its own.")
                        .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    Button { session.startScene() } label: { Text("Edit this photo").pill(selected: true) }
                        .buttonStyle(.plain)
                }
                .padding(.horizontal, 32)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onChange(of: session.edit.scene == nil) { _, off in if off { adjusting = false } }
    }

    private func main(_ scene: SceneEdit) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(SceneMood.allCases) { mood in
                            chip(mood.rawValue, on: scene.mood == mood) { session.changeScene { $0.mood = mood } }
                        }
                    }
                }
                Button { adjusting = true } label: { Text("Adjust").font(.subheadline.weight(.medium)).tapArea() }
                    .buttonStyle(.plain)
            }
            .padding(.horizontal)
            HStack(spacing: 6) {
                tool("Subject", "person.crop.square", .pick)
                tool("Light", "sun.max", .light)
                tool("Bring out", "plus.circle", .accent)
                tool("Tone down", "minus.circle", .shade)
            }
            .padding(.horizontal)
            HStack(spacing: 14) {
                LabeledSlider(title: "Strength", value: session.sceneBinding(\.strength, 1), range: 0...1, neutral: 1,
                              format: { "\(Int(($0 * 100).rounded()))%" })
                Button { session.showParts.toggle() } label: {
                    VStack(spacing: 2) {
                        Image(systemName: session.showParts ? "eye.fill" : "eye").font(.system(size: 20))
                        Text("Parts").font(.caption)
                    }
                    .foregroundStyle(session.showParts ? Theme.accent : .secondary)
                    .frame(minWidth: 52, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(session.showParts ? "Hide parts" : "Show parts")
            }
            .padding(.horizontal)
            if session.showParts {
                row {
                    ForEach(session.sceneParts.filter { $0 != .background && $0 != .glow }) { part in
                        HStack(spacing: 5) {
                            Circle().fill(Color(rgb: part.color)).frame(width: 10, height: 10)
                            Text(part.name).font(.caption)
                        }
                    }
                }
            } else {
                Text(session.sceneSummary)
                    .font(.caption).foregroundStyle(.secondary).lineLimit(4)
                    .padding(.horizontal)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 12)
    }

    private func tools(_ tool: SceneTool, _ scene: SceneEdit) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if tool.isSubject {
                row {
                    ForEach(SubjectKind.allCases) { kind in
                        chip(kind.rawValue, on: scene.kind == kind) { session.setKind(kind) }
                    }
                }
                row {
                    chip("Tap", on: tool == .pick) { session.sceneTool = .pick }
                    chip("Circle", on: tool == .circle) { session.sceneTool = .circle }
                    chip("Add", on: tool == .add) { session.sceneTool = .add }
                    chip("Remove", on: tool == .remove) { session.sceneTool = .remove }
                }
            } else {
                Text(tool.hint + ".")
                    .font(.subheadline).foregroundStyle(.secondary)
                    .padding(.horizontal)
                if session.sceneParts.contains(tool.part) {
                    amount(tool.part).padding(.horizontal)
                }
            }
            Spacer(minLength: 0)
            HStack {
                if tool == .light {
                    Button { resetLight() } label: { Text("Auto light").tapArea() }
                } else if hasMarks(tool, scene) {
                    Button { session.clearSceneTool() } label: { Text(tool.isSubject ? "Let Grade pick" : "Clear").tapArea() }
                }
                Spacer()
                chip("Done", on: true) { session.sceneTool = nil }
            }
            .font(.subheadline)
            .buttonStyle(.plain)
            .padding(.horizontal)
        }
        .padding(.top, 12)
        .padding(.bottom, 4)
    }

    private func hasMarks(_ tool: SceneTool, _ scene: SceneEdit) -> Bool {
        switch tool.part {
        case .subject: return !scene.focus.isEmpty
        case .accent: return !scene.accent.isEmpty
        case .shade: return !scene.shade.isEmpty
        default: return false
        }
    }

    private func resetLight() {
        guard let name = session.edit.scene?.photo, let read = SceneMapStore.shared.scene(for: name) else { return }
        Task {
            let light = await Task.detached(priority: .userInitiated) { read.guess.light }.value
            session.changeScene { $0.light = light }
        }
    }

    private func fineTune(_ scene: SceneEdit) -> some View {
        ScrollView {
            VStack(spacing: 10) {
                HStack {
                    Button("Turn off") {
                        adjusting = false
                        session.stopScene()
                    }
                    .font(.subheadline)
                    Spacer()
                    chip("Done", on: true) { adjusting = false }
                }
                ForEach(session.sceneParts) { amount($0) }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
    }

    private func amount(_ part: ScenePart) -> some View {
        LabeledSlider(title: part.name, value: session.amountBinding(part), range: 0...2, neutral: 1,
                      format: { "\(Int(($0 * 100).rounded()))%" })
    }

    private func row<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6, content: content)
                .padding(.horizontal)
        }
    }

    private func tool(_ title: String, _ symbol: String, _ which: SceneTool) -> some View {
        Button { session.sceneTool = which } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 17)).accessibilityHidden(true)
                Text(title).font(.caption.weight(.medium)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 12))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func chip(_ title: String, _ symbol: String? = nil, on: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let symbol { Image(systemName: symbol).imageScale(.small).accessibilityHidden(true) }
                Text(title)
            }
            .pill(selected: on)
        }
        .buttonStyle(.plain)
    }
}
