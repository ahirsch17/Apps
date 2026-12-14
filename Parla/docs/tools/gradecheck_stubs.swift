import Foundation
enum CharacterStage: String, Codable, Hashable { case stranger, friend, ally }
extension Language { var needsCloudSpeech: Bool { self == .tagalog } }
