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
            // The island is already on Home behind this screen, so its picture is ready at once.
            prepareShare(island: await HarborSceneView.picture())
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
