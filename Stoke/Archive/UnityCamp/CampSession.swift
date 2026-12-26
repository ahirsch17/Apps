import Foundation
import Observation

/// Ephemeral Unity-camp UI state shared by chrome + launcher.
@Observable
@MainActor
final class CampSession {
    static let shared = CampSession()

    var focusOpen = false
    var toast: String?
    var didMutateThisVisit = false

    /// Compact Clash-style focus card (fed from Unity selection).
    var sheetTitle = ""
    var sheetMeta = ""
    var sheetWood = 0
    var sheetStone = 0
    var sheetCanAct = false
    var sheetIsBuild = false
    var sheetBlock = ""
    var sheetKind = ""

    func flash(_ message: String) {
        toast = message
        Task {
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            if toast == message { toast = nil }
        }
    }

    func applySheet(
        open: Bool,
        title: String = "",
        meta: String = "",
        wood: Int = 0,
        stone: Int = 0,
        canAct: Bool = false,
        isBuild: Bool = false,
        block: String = "",
        kind: String = ""
    ) {
        focusOpen = open
        guard open else { return }
        sheetTitle = title
        sheetMeta = meta
        sheetWood = wood
        sheetStone = stone
        sheetCanAct = canAct
        sheetIsBuild = isBuild
        sheetBlock = block
        sheetKind = kind
    }

    func resetVisit() {
        focusOpen = false
        toast = nil
        didMutateThisVisit = false
        sheetTitle = ""
        sheetMeta = ""
        sheetBlock = ""
        sheetKind = ""
    }
}
