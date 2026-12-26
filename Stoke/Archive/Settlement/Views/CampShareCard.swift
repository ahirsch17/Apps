import SwiftUI

/// A still image of the camp for Messages. Family members see each other's camps this way, since
/// there's no shared account yet.
struct CampShareCardView: View {
    let buildings: [BuildingKind]
    var look = CampLook()
    let name: String
    let week: Int
    let streak: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(name.isEmpty ? "My camp" : "\(name)'s camp")
                    .font(.system(.title2, design: .serif).weight(.semibold))
                    .foregroundStyle(StokeTheme.ink)
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(StokeTheme.inkMuted)
            }

            SettlementSceneView(buildings: buildings, style: .card, look: look)

            HStack {
                Text("Built with Stoke")
                    .font(.caption)
                    .foregroundStyle(StokeTheme.inkMuted)
                Spacer()
                Text("Week \(week)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(StokeTheme.terracottaDeep)
            }
        }
        .padding(20)
        .frame(width: 360)
        .background(StokeTheme.cream)
    }

    private var summary: String {
        let standing = buildings.count - 1
        let buildingText = standing == 0 ? "Just the campfire" : "\(standing) \(standing == 1 ? "building" : "buildings")"
        if streak >= 2 {
            return "\(buildingText) · \(streak)-week goal streak"
        }
        return buildingText
    }
}

/// Shares the camp as an image. Same pattern as the weekly snapshot: prepared ahead, so the tap is instant.
struct ShareCampLink: View {
    let buildings: [BuildingKind]
    var look = CampLook()
    let name: String
    let week: Int
    let streak: Int

    @State private var image: Image?

    var body: some View {
        Group {
            if let image {
                ShareLink(item: image, preview: SharePreview("My Stoke camp", image: image)) {
                    label
                }
            } else {
                Button {
                    prepare()
                } label: {
                    label
                }
            }
        }
        .task(id: key) {
            prepare()
        }
    }

    private var label: some View {
        Label("Share camp", systemImage: "square.and.arrow.up")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(StokeTheme.terracottaDeep)
    }

    private var key: String {
        "\(buildings.count)-\(week)-\(streak)-\(name)-\(look.levels)-\(look.palisade)-\(look.banner)"
    }

    @MainActor
    private func prepare() {
        let renderer = ImageRenderer(
            content: CampShareCardView(buildings: buildings, look: look, name: name, week: week, streak: streak)
        )
        renderer.scale = 3
        if let uiImage = renderer.uiImage {
            image = Image(uiImage: uiImage)
        }
    }
}
