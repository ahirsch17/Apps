import simd
import SwiftUI

struct ColorPanel: View {
    @Bindable var session: EditSession

    var body: some View {
        if session.mode == .drawMask {
            MaskTools(session: session)
        } else if session.edit.shifts.isEmpty {
            emptyState
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    shiftChips
                    if let shift = session.activeShift {
                        ShiftEditor(session: session, shift: shift)
                    }
                }
                .padding()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Text("Change one color, like teeth, sky or grass.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if !session.foundColors.isEmpty {
                foundChips
            }
            Button {
                session.startPicking()
            } label: {
                Label(session.mode == .pickColor ? "Tap the photo" : "Pick a color", systemImage: "eyedropper")
                    .font(.headline)
                    .padding(.horizontal, 22)
                    .frame(minHeight: 48)
                    .background(Theme.accent, in: Capsule())
                    .foregroundStyle(.black)
            }
        }
        .padding()
        .frame(maxHeight: .infinity)
    }

    private var shiftChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(session.edit.shifts) { shift in
                    Button {
                        session.activeShiftID = shift.id
                        session.mode = .view
                    } label: {
                        HStack(spacing: 4) {
                            Swatch(color: shift.target, size: 20)
                            Image(systemName: "arrow.right").font(.caption2.weight(.bold)).accessibilityHidden(true)
                            Swatch(color: shift.params.result, size: 20)
                            if !shift.strokes.isEmpty {
                                Image(systemName: "scribble").font(.caption2)
                            }
                        }
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .background(
                            Capsule().fill(shift.id == session.activeShiftID ? Theme.accent.opacity(0.25) : Theme.card)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Color change")
                    .accessibilityAddTraits(shift.id == session.activeShiftID ? .isSelected : [])
                }
                Button {
                    session.startPicking()
                } label: {
                    Label("Add", systemImage: "plus").pill(selected: session.mode == .pickColor)
                }
                .buttonStyle(.plain)

                let unused = session.foundColors.filter { found in
                    !session.edit.shifts.contains { shift in
                        let samePoint = shift.samplePoint.map { simd_distance($0, found.point) < 0.02 } ?? false
                        return samePoint || simd_distance(shift.target, found.color) < 0.03
                    }
                }
                if !unused.isEmpty {
                    Divider().frame(height: 22)
                    ForEach(unused) { found in
                        Button { session.pick(found) } label: {
                            Text(found.name).pill()
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var foundChips: some View {
        VStack(spacing: 8) {
            Text("Found in this photo")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(session.foundColors) { found in
                        Button { session.pick(found) } label: {
                            HStack(spacing: 6) {
                                Swatch(color: found.color, size: 18)
                                Text(found.name).font(.subheadline.weight(.medium))
                            }
                            .pill()
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

private struct ShiftEditor: View {
    @Bindable var session: EditSession
    let shift: ColorShift

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Swatch(color: shift.target, size: 34)
                Image(systemName: "arrow.right").foregroundStyle(.secondary)
                ColorPicker("Exact color", selection: session.resultColorBinding, supportsOpacity: false)
                    .labelsHidden()
                Spacer()
                tool("Repick", symbol: "eyedropper") { session.startPicking(replacingActive: true) }
                tool(session.showSelection ? "Hide area" : "Show area", symbol: "circle.lefthalf.filled") { session.showSelection.toggle() }
                tool("Delete", symbol: "trash") { session.deleteActiveShift() }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ShiftPreset.suggestions(for: shift.target)) { preset in
                        Button { session.applyPreset(preset) } label: {
                            HStack(spacing: 6) {
                                Swatch(color: preset.preview(from: shift.target), size: 18)
                                Text(preset.name)
                            }
                            .pill(selected: isApplied(preset))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            LabeledSlider(
                title: "Range of similar colors",
                value: session.shiftBinding(\.range),
                range: 0...1,
                neutral: 0.4,
                format: { $0 < 0.25 ? "Narrow" : $0 < 0.6 ? "Medium" : "Wide" }
            )
            LabeledSlider(title: "Lightness", value: session.shiftBinding(\.lightness))
            LabeledSlider(title: "Intensity", value: session.shiftBinding(\.chroma))
            LabeledSlider(
                title: "Hue",
                value: session.shiftBinding(\.hueShift),
                range: -60...60,
                format: { signed($0) + "°" }
            )

            Divider()

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Where").font(.subheadline)
                    Text(shift.strokes.isEmpty ? "Whole photo" : "Only the area you drew")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(shift.strokes.isEmpty ? "Draw area" : "Edit area") {
                    session.maskTool = shift.strokes.isEmpty ? .lasso : .brush
                    session.mode = .drawMask
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private func tool(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 17)).frame(height: 20)
                Text(title).font(.caption)
            }
            .frame(minWidth: 58, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func isApplied(_ preset: ShiftPreset) -> Bool {
        shift.lightness == preset.lightness && shift.chroma == preset.chroma && shift.hueShift == preset.hueShift
    }
}

private struct MaskTools: View {
    @Bindable var session: EditSession

    var body: some View {
        VStack(spacing: 14) {
            Picker("Tool", selection: $session.maskTool) {
                ForEach(EditSession.MaskTool.allCases) { tool in
                    Label(tool.rawValue, systemImage: tool.symbol).tag(tool)
                }
            }
            .pickerStyle(.segmented)

            if session.maskTool == .brush || session.maskTool == .erase {
                HStack {
                    Image(systemName: "circle.fill").font(.system(size: 6))
                    Slider(value: $session.brushSize, in: 8...120) { Text("Brush size") }
                    Image(systemName: "circle.fill").font(.system(size: 16))
                }
                .foregroundStyle(.secondary)
            }

            LabeledSlider(
                title: "Edge softness",
                value: session.shiftBinding(\.feather),
                range: 0...0.08,
                neutral: 0.025,
                format: { "\(Int(($0 / 0.08 * 100).rounded()))%" }
            )

            HStack {
                Button { session.undoStroke() } label: { Label("Undo", systemImage: "arrow.uturn.backward").tapArea() }
                    .disabled(session.activeShift?.strokes.isEmpty ?? true)
                Spacer()
                Button(role: .destructive) { session.clearMask() } label: { Text("Clear").tapArea() }
                    .disabled(session.activeShift?.strokes.isEmpty ?? true)
                Spacer()
                Button("Done") { session.mode = .view }
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(.black)
            }
            .font(.subheadline)

            Spacer(minLength: 0)
        }
        .padding()
    }
}
