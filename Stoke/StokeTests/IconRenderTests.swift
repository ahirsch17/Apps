import SwiftUI
import XCTest
@testable import Stoke

/// Renders the app icon to /tmp so the artwork can be inspected and copied into the asset catalog.
@MainActor
final class IconRenderTests: XCTestCase {
    func testRenderAppIcon() throws {
        let renderer = ImageRenderer(content: StokeIconArt())
        renderer.scale = 1
        let image = try XCTUnwrap(renderer.uiImage)
        // Opaque RGB, no alpha channel: the App Store rejects icons with transparency.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let opaque = UIGraphicsImageRenderer(size: CGSize(width: 1024, height: 1024), format: format).image { _ in
            image.draw(in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
        }
        let dir = URL(fileURLWithPath: "/tmp/stoke-icon", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try XCTUnwrap(opaque.pngData()).write(to: dir.appendingPathComponent("StokeAppIcon.png"))
    }
}
