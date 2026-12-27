import Foundation
import SwiftUI
import Combine

// Per-user friend preferences: starred close friends and visibility toggles
@MainActor
final class FriendPreferencesStore: ObservableObject {
    @Published private(set) var starredFriendIds: Set<String> = []
    @Published private(set) var shareFreeTimeWith: Set<String> = []
    /// People whose requests were ignored. They aren't told.
    @Published private(set) var ignoredIds: Set<String> = []

    private var userId: String?
    private var starredKey: String { "sparq.starred.\(userId ?? "guest")" }
    private var shareKey: String { "sparq.shareFree.\(userId ?? "guest")" }

    private var ignoredKey: String { "sparq.ignored.\(userId ?? "guest")" }

    func ignore(_ id: String) {
        ignoredIds.insert(id)
        save(ignoredIds, key: ignoredKey)
    }

    func bind(userId: String, friendIds: [String]) {
        self.userId = userId
        starredFriendIds = Set(loadIds(key: starredKey))
        ignoredIds = Set(loadIds(key: ignoredKey))
        let savedShare = Set(loadIds(key: shareKey))
        shareFreeTimeWith = savedShare.isEmpty ? Set(friendIds) : savedShare
    }

    func isStarred(_ friendId: String) -> Bool {
        starredFriendIds.contains(friendId)
    }

    func setStarred(_ friendId: String, starred: Bool) {
        if starred {
            starredFriendIds.insert(friendId)
        } else {
            starredFriendIds.remove(friendId)
        }
        save(starredFriendIds, key: starredKey)
    }

    func toggleStar(_ friendId: String) {
        setStarred(friendId, starred: !isStarred(friendId))
    }

    func sharesFreeTime(with friendId: String) -> Bool {
        shareFreeTimeWith.contains(friendId)
    }

    func setSharesFreeTime(_ allowed: Bool, with friendId: String) {
        if allowed {
            shareFreeTimeWith.insert(friendId)
        } else {
            shareFreeTimeWith.remove(friendId)
        }
        save(shareFreeTimeWith, key: shareKey)
        onSharePreferenceChanged?(friendId, allowed)
    }

    /// Apply server-side share prefs (source of truth after sync).
    func applyServerSharePrefs(_ friendIds: [String]) {
        shareFreeTimeWith = Set(friendIds)
        save(shareFreeTimeWith, key: shareKey)
    }

    var onSharePreferenceChanged: ((String, Bool) -> Void)?

    private func loadIds(key: String) -> [String] {
        UserDefaults.standard.stringArray(forKey: key) ?? []
    }

    private func save(_ ids: Set<String>, key: String) {
        UserDefaults.standard.set(Array(ids), forKey: key)
    }
}
