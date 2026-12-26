import SwiftUI

/// Shares only the branded Stoke card image (no caption text).
struct ShareProgressLink<Label: View>: View {
    @Environment(ProgramStore.self) private var programStore
    @ViewBuilder var label: () -> Label

    @State private var shareImage: Image?
    @State private var useTextOnly = false

    var body: some View {
        Group {
            if useTextOnly {
                ShareLink(item: "Stoke weekly progress") {
                    label()
                }
            } else if let shareImage {
                ShareLink(
                    item: shareImage,
                    preview: SharePreview("My week in Stoke", image: shareImage)
                ) {
                    label()
                }
            } else {
                Button {
                    prepareShare()
                } label: {
                    label()
                }
            }
        }
        .task(id: shareKey) {
            // A card right away, then one with the island once it has had a moment to draw.
            prepareShare()
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled, let island = await HarborSceneView.picture() else { return }
            prepareShare(island: island)
        }
    }

    private var shareKey: String {
        "\(Int(programStore.weekPoints.rounded()))-\(programStore.periodTarget)-\(programStore.consecutiveWeeksMet)-\(programStore.displayName)-\(programStore.harbor.completedProjects.count)"
    }

    @MainActor
    private func prepareShare(island: UIImage? = nil) {
        if let ui = programStore.shareProgressUIImage(island: island) {
            shareImage = Image(uiImage: ui)
            useTextOnly = false
        } else {
            shareImage = nil
            useTextOnly = true
        }
    }
}
