import SwiftUI
import UIKit

/// Sheet / card thumbnails — same pixels as the CampInk map sprites.
struct BuildingArt: View {
    let kind: BuildingKind
    let index: Int
    /// Visual tier. Levels change props / annexes in CampInk.
    var level: Int = 1

    var body: some View {
        let _ = index // reserved for cottage color variants later
        Image(uiImage: CampInk.buildingImage(kind: kind, level: max(1, level)))
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: 60, height: 56)
    }
}

// MARK: - Shared shapes (kept for any non-building callers)

struct TriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
