import PhotosUI
import SwiftUI

struct LooksPanel: View {
    @Bindable var session: EditSession
    @State private var category: LookCategory?
    @State private var importing = false
    @State private var renaming: Look?
    @State private var newName = ""

    private var library: LookLibrary { session.library }

    private var isMatched: Bool {
        if case .match = session.edit.base { return true }
        return false
    }

    private var categories: [LookCategory] {
        LookCategory.allCases.filter { $0 != .yours || !library.custom.isEmpty }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    Button { session.toggleAuto() } label: {
                        Text("Cinematic").pill(selected: session.isAutoApplied)
                    }
                    Divider().frame(height: 18)
                    chip("All", selected: category == nil) { category = nil }
                    ForEach(categories) { c in
                        chip(c.rawValue, selected: category == c) { category = c }
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 10) {
                    Button { session.choose(.original) } label: {
                        LookTile(name: "Original", image: session.original, selected: session.edit.base == .original)
                    }

                    if isMatched {
                        LookTile(name: "Matched", image: session.preview, selected: true)
                    }

                    ForEach(library.looks(in: category)) { look in
                        tile(look)
                    }

                    if category == nil || category == .yours {
                        Button { importing = true } label: {
                            VStack(spacing: 6) {
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                                    .foregroundStyle(.secondary)
                                    .frame(width: 76, height: 76)
                                    .overlay(Image(systemName: "square.and.arrow.down").foregroundStyle(.secondary))
                                Text("Import .cube").font(.caption).frame(width: 80)
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
            }
            .frame(height: 102)

            HStack(spacing: 14) {
                if session.edit.base != .original {
                    LabeledSlider(
                        title: "Strength",
                        value: $session.edit.strength,
                        range: 0...1,
                        neutral: 1,
                        format: { "\(Int(($0 * 100).rounded()))%" }
                    )
                } else {
                    Text("Tap a look to try it.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                Button { session.edit.protectSkin.toggle() } label: {
                    VStack(spacing: 2) {
                        Image(systemName: session.edit.protectSkin ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20))
                        Text("Keep skin").font(.caption)
                    }
                    .foregroundStyle(session.edit.protectSkin ? Theme.accent : .secondary)
                    .frame(minWidth: 60, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(session.edit.protectSkin ? "Skin protection on" : "Skin protection off")
            }
            .padding(.horizontal)
            Spacer(minLength: 0)
        }
        .padding(.top, 12)
        .fileImporter(isPresented: $importing, allowedContentTypes: CubeFile.contentTypes) { result in
            if case .success(let url) = result {
                session.importCube(url)
            }
        }
        .alert("Rename look", isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField("Name", text: $newName)
            Button("Save") {
                if let look = renaming { library.rename(look, to: newName) }
            }
            Button("Cancel", role: .cancel) {}
        }
        .onChange(of: session.edit.protectSkin) { _, _ in
            session.loadLookThumbs()
        }
    }

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .pill(selected: selected)
        }
    }

    private func tile(_ look: Look) -> some View {
        Button { session.choose(.look(look.id)) } label: {
            LookTile(name: look.name, image: session.lookThumbs[look.id], selected: session.edit.base == .look(look.id))
        }
        .contextMenu {
            if !look.isBuiltIn {
                Button("Rename") {
                    newName = look.name
                    renaming = look
                }
                Button("Delete", role: .destructive) {
                    if session.edit.base == .look(look.id) { session.choose(.original) }
                    library.delete(look)
                }
            }
        }
    }
}

struct TunePanel: View {
    @Bindable var session: EditSession

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Button { session.toggleAuto() } label: {
                    Text(session.isAutoApplied ? "Cinematic grade on" : "Cinematic grade")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Capsule().fill(session.isAutoApplied ? Theme.accent : Theme.card))
                        .foregroundStyle(session.isAutoApplied ? Color.black : Color.primary)
                }
                .buttonStyle(.plain)

                section("Light")
                LabeledSlider(title: "Brightness", value: $session.edit.tune.brightness)
                LabeledSlider(title: "Contrast", value: $session.edit.tune.contrast)
                LabeledSlider(title: "Blacks", value: $session.edit.tune.blacks)
                LabeledSlider(title: "Recover highlights", value: $session.edit.effects.highlights, range: 0...1, format: percent)
                LabeledSlider(title: "Lift shadows", value: $session.edit.effects.shadows, range: 0...1, format: percent)

                section("Color")
                LabeledSlider(title: "Warmth", value: $session.edit.tune.warmth)
                LabeledSlider(title: "Tint", value: $session.edit.tune.tint)
                LabeledSlider(
                    title: "Saturation",
                    value: $session.edit.tune.saturation,
                    range: 0...2,
                    neutral: 1,
                    format: { signed(($0 - 1) * 100) }
                )
                LabeledSlider(title: "Vibrance", value: $session.edit.tune.vibrance)

                section("Finish")
                LabeledSlider(title: "Clarity", value: $session.edit.effects.clarity)
                LabeledSlider(title: "Fade", value: $session.edit.tune.fade, range: 0...1, format: percent)
                LabeledSlider(title: "Soften highlights", value: $session.edit.tune.highlightRolloff, range: 0...1, format: percent)
                LabeledSlider(title: "Glow", value: $session.edit.effects.glow, range: 0...1, format: percent)
                LabeledSlider(title: "Vignette", value: $session.edit.effects.vignette, range: 0...1, format: percent)
                LabeledSlider(title: "Grain", value: $session.edit.effects.grain, range: 0...1, format: percent)

                section("Split tone")
                HueSlider(title: "Shadow color", hue: $session.edit.tune.shadowHue)
                LabeledSlider(title: "Shadow amount", value: $session.edit.tune.shadowAmount, range: 0...1, format: percent)
                HueSlider(title: "Highlight color", hue: $session.edit.tune.highlightHue)
                LabeledSlider(title: "Highlight amount", value: $session.edit.tune.highlightAmount, range: 0...1, format: percent)

                Toggle("Black & white", isOn: $session.edit.tune.monochrome)
                    .font(.subheadline)
                    .tint(.gray)

                Button {
                    var next = session.edit
                    next.tune = .neutral
                    next.effects = .none
                    session.edit = next
                } label: {
                    Text("Reset").tapArea()
                }
                .font(.subheadline)
                .disabled(session.edit.tune == .neutral && session.edit.effects == .none)
                .padding(.top, 4)
            }
            .padding()
        }
    }

    private func percent(_ value: Float) -> String {
        "\(Int((value * 100).rounded()))"
    }

    private func section(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 6)
    }
}

struct CropPanel: View {
    @Bindable var session: EditSession

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(CropAspect.allCases) { aspect in
                        Button {
                            session.edit.crop = Crop(aspect: aspect, center: session.edit.crop.center, zoom: session.edit.crop.zoom)
                        } label: {
                            VStack(spacing: 4) {
                                AspectIcon(ratio: aspect.ratio ?? session.item.aspectRatio)
                                Text(aspect.rawValue).font(.caption.weight(.semibold))
                            }
                            .frame(width: 66, height: 64)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(session.edit.crop.aspect == aspect ? Theme.accent.opacity(0.25) : Theme.card)
                            )
                            .foregroundStyle(session.edit.crop.aspect == aspect ? Theme.accent : .primary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(session.edit.crop.aspect == aspect ? .isSelected : [])
                    }
                }
                .padding(.horizontal)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text(session.edit.crop.aspect.hint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                LabeledSlider(
                    title: "Zoom",
                    value: $session.edit.crop.zoom,
                    range: 1...3,
                    neutral: 1,
                    format: { String(format: "%.1f×", $0) }
                )
                Button { session.edit.crop = Crop() } label: { Text("Reset").tapArea() }
                    .font(.subheadline)
                    .disabled(session.edit.crop.isIdentity)
            }
            .padding(.horizontal)
            Spacer(minLength: 0)
        }
        .padding(.top, 14)
    }
}

private struct AspectIcon: View {
    let ratio: CGFloat

    var body: some View {
        let w: CGFloat = ratio >= 1 ? 26 : 26 * ratio
        let h: CGFloat = ratio >= 1 ? 26 / ratio : 26
        RoundedRectangle(cornerRadius: 3)
            .strokeBorder(lineWidth: 1.5)
            .frame(width: w, height: h)
            .frame(width: 28, height: 28)
    }
}

struct MatchPanel: View {
    @Bindable var session: EditSession
    @Environment(MediaStore.self) private var store
    @State private var pick: PhotosPickerItem?
    @State private var naming = false
    @State private var name = ""

    private var isMatched: Bool {
        if case .match = session.edit.base { return true }
        return false
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Copy the colors from another photo or a movie still.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    if let reference = session.referenceThumb, isMatched {
                        Image(uiImage: reference)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 56, height: 56)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    PhotosPicker(selection: $pick, matching: .images) {
                        Label(isMatched ? "Choose another" : "Choose a reference photo", systemImage: "photo")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 16)
                            .frame(minHeight: 44)
                            .background(Theme.card, in: Capsule())
                    }
                }

                let others = store.items.filter { $0.id != session.item.id }
                if !others.isEmpty {
                    Text("Or match one of your own")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(others) { other in
                                Button { session.match(to: other) } label: {
                                    Image(uiImage: other.displayThumbnail)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 56, height: 56)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                                .accessibilityLabel("Match this photo")
                            }
                        }
                    }
                }

                if isMatched {
                    LabeledSlider(
                        title: "Amount",
                        value: $session.edit.strength,
                        range: 0...1,
                        neutral: 0.8,
                        format: { "\(Int(($0 * 100).rounded()))%" }
                    )
                    HStack {
                        Button {
                            name = ""
                            naming = true
                        } label: {
                            Text("Save as look").tapArea()
                        }
                        Spacer()
                        Button(role: .destructive) { session.choose(.original) } label: { Text("Remove").tapArea() }
                    }
                    .font(.subheadline)
                }
            }
            .padding()
        }
        .onChange(of: pick) { _, newValue in
            guard let newValue else { return }
            Task {
                await session.matchReference(newValue)
                pick = nil
            }
        }
        .alert("Save look", isPresented: $naming) {
            TextField("Name", text: $name)
            Button("Save") { session.saveCurrentLook(named: name) }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Saved matches adapt to each photo you use them on.")
        }
    }
}
