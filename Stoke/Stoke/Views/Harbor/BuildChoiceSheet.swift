import SwiftUI

/// Everything that could go up next, as it will look. Planks already laid count toward whatever is picked, so there's
/// no wrong moment to change your mind, and someone who never opens this still gets the usual order.
struct BuildChoiceSheet: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    /// A build was picked: time to go and look at its plot.
    var onPick: () -> Void

    var body: some View {
        let harbor = programStore.harbor
        let options = harbor.buildOptions, places = harbor.placeOptions
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("What's next?")
                        .font(Logbook.heading(28))
                        .foregroundStyle(Logbook.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(Self.plankLine(harbor))
                        .font(Logbook.text(15))
                        .foregroundStyle(Logbook.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if places.count > 1 {
                    VStack(alignment: .leading, spacing: 10) {
                        LogLabel("The island grows into")
                        ForEach(places, id: \.index) { place in
                            placeCard(place, isPicked: place == harbor.chapter?.chapter)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    LogLabel(places.count > 1 ? "Starting with" : harbor.chapter?.chapter.name ?? "Mend next")
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .top), count: typeSize.isAccessibilitySize ? 1 : 2), spacing: 10) {
                        ForEach(options) { option in
                            buildCard(option, harbor: harbor)
                        }
                    }
                }
            }
            .padding(20)
            .padding(.top, 8)
        }
        .background(Logbook.paper)
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.light)
    }

    static func plankLine(_ harbor: HarborState) -> String {
        let total = harbor.currentProject.planks, laid = harbor.currentPlanks
        guard laid > 0 else { return "Each one takes \(total) planks." }
        return "Each one takes \(total) planks. The \(laid) already laid \(laid == 1 ? "counts" : "count") toward any of them."
    }

    private func placeCard(_ place: HarborChapter, isPicked: Bool) -> some View {
        Button {
            LogHaptics.tick()
            withAnimation(.easeOut(duration: 0.2)) { programStore.grow(into: place) }
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(place.name).font(Logbook.heading(17)).foregroundStyle(Logbook.ink)
                    Text(place.features.map(\.name).enumerated().map { $0 == 0 ? $1 : $1.prefix(1).lowercased() + $1.dropFirst() }.joined(separator: ", "))
                        .font(Logbook.text(14))
                        .foregroundStyle(Logbook.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                BuildPicture(picture: .feature(place.features[0]), size: 64)
            }
            .padding(14)
            .choiceCard(isPicked: isPicked)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }

    private func buildCard(_ option: HarborBuildOrder.Option, harbor: HarborState) -> some View {
        let isPicked = option.project == harbor.currentProject
        return Button {
            LogHaptics.thunk()
            programStore.build(option)
            dismiss()
            onPick()
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                BuildPicture(picture: harbor.order.picture(of: option.project), size: 92)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 4)
                Text(option.project.name)
                    .font(Logbook.heading(16))
                    .foregroundStyle(Logbook.ink)
                Text(harbor.benefit(of: option.project))
                    .font(Logbook.text(14))
                    .foregroundStyle(Logbook.inkSoft)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(14)
            .choiceCard(isPicked: isPicked)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
        .accessibilityHint("Builds this next")
    }
}

/// Something you can build, cut from its own model.
struct BuildPicture: View {
    let picture: HarborPicture
    let size: CGFloat

    var body: some View {
        Image(picture.name)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

private extension View {
    func choiceCard(isPicked: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        return background(isPicked ? Logbook.paperDeep : Logbook.paper, in: shape)
            .overlay { shape.strokeBorder(isPicked ? Logbook.seafoam : Logbook.inkFaint, lineWidth: isPicked ? 2.5 : 1.5) }
            .overlay(alignment: .topTrailing) {
                if isPicked {
                    InkIconView(.check, size: 14, color: .white, weight: 2.6)
                        .frame(width: 24, height: 24)
                        .background(Logbook.seafoam, in: Circle())
                        .offset(x: 6, y: -6)
                        .accessibilityHidden(true)
                }
            }
            .contentShape(shape)
    }
}
