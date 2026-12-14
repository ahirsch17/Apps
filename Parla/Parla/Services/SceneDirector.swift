import Foundation
import Combine

/// Watches transcripts and picks a keyword scene overlay without touching audio.
@MainActor
final class SceneDirector: ObservableObject {
    @Published private(set) var activeOverlay: String?
    @Published private(set) var baseScene: String = "scene_cafe"

    private var lexicon: [KeywordScene] = []
    private var lastMatch: String?
    /// When a beat sets the sky/street cue up front, speech must not swap it after you talk.
    private var beatLocked = false

    func configure(chapter: StoryChapter) {
        baseScene = chapter.sceneAsset
        lexicon = chapter.keywordScenes
        activeOverlay = nil
        lastMatch = nil
        beatLocked = false
    }

    func resetOverlay() {
        activeOverlay = nil
        lastMatch = nil
        beatLocked = false
    }

    /// Show the visual *before* the learner speaks (sun → then “hace sol”). Locked for this beat.
    func setBeatOverlay(_ asset: String?) {
        let next = asset?.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolved = (next?.isEmpty == false) ? next : nil
        lastMatch = resolved
        activeOverlay = resolved
        beatLocked = resolved != nil
    }

    /// Call on every transcript update. Never blocks or speaks.
    /// Skipped while a beat overlay is locked — the picture is the prompt, not a reward after the word.
    func observe(transcript: String) {
        guard !beatLocked else { return }
        let normalized = SpeechGrade.normalize(transcript)
        guard !normalized.isEmpty else { return }
        let tokens = Set(normalized.split(separator: " ").map(String.init))

        for entry in lexicon {
            let hit = entry.keys.contains { key in
                let k = SpeechGrade.normalize(key)
                if tokens.contains(k) { return true }
                return tokens.contains { SpeechGrade.wordHits($0, token: k) }
            }
            if hit, entry.asset != lastMatch {
                lastMatch = entry.asset
                activeOverlay = entry.asset
                return
            }
        }
    }

    var displayScene: String { activeOverlay ?? baseScene }
}
