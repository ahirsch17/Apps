import Foundation

/// Cleans up and checks the names players type in.
enum NameRules {
  static let maxLength = 14

  enum Problem: Equatable {
    case empty, tooLong, unkind

    var message: String {
      switch self {
      case .empty: return "Type your name first."
      case .tooLong: return "Keep your name to \(NameRules.maxLength) characters or fewer."
      case .unkind: return "Please choose a different name."
      }
    }
  }

  /// Trims, collapses spaces, and drops control and invisible characters.
  static func clean(_ text: String) -> String {
    let kept = text.unicodeScalars.filter { scalar in
      switch scalar.properties.generalCategory {
      case .control, .format, .lineSeparator, .paragraphSeparator, .surrogate, .privateUse, .unassigned:
        return false
      default:
        return true
      }
    }
    return String(String.UnicodeScalarView(kept))
      .split(whereSeparator: \.isWhitespace)
      .joined(separator: " ")
  }

  static func problem(_ text: String) -> Problem? {
    let name = clean(text)
    if name.isEmpty { return .empty }
    if name.count > maxLength || name.utf8.count > 80 { return .tooLong }
    if isUnkind(name) { return .unkind }
    return nil
  }

  static func same(_ a: String, _ b: String) -> Bool {
    a.compare(b, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
  }

  private static func isUnkind(_ name: String) -> Bool {
    let folded = name.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    let swaps: [Character: Character] = ["0": "o", "1": "i", "3": "e", "4": "a", "5": "s", "7": "t", "@": "a", "$": "s", "!": "i", "|": "i"]
    let mapped = String(folded.map { swaps[$0] ?? $0 })
    let words = mapped.split { !$0.isLetter }.map(String.init)
    let joined = words.joined()
    let squeezed = squeeze(joined)

    if anywhere.contains(where: { joined.contains($0) || squeezed.contains($0) }) { return true }
    if words.contains(where: { whole.contains($0) || whole.contains(squeeze($0)) }) { return true }
    // Spaced-out letters such as "a s s".
    if words.count > 1, words.allSatisfy({ $0.count == 1 }), whole.contains(joined) { return true }
    return false
  }

  /// "fuuuck" becomes "fuck".
  private static func squeeze(_ text: String) -> String {
    var out = ""
    for c in text where out.last != c { out.append(c) }
    return out
  }

  private static let anywhere = [
    "fuck", "shit", "bitch", "cunt", "nigg", "faggot", "whore", "slut", "pussy", "penis", "vagina",
    "porno", "rapist", "retard", "asshole", "bastard", "dildo", "jizz", "wanker", "hitler",
    "tranny", "wetback", "motherf", "dickhead", "cocksuck", "blowjob", "handjob",
  ]

  private static let whole: Set<String> = [
    "ass", "arse", "cock", "dick", "fag", "cum", "tit", "tits", "sex", "sexy", "anal", "anus", "rape",
    "spic", "dyke", "kkk", "piss", "boob", "boobs", "prick", "gook", "porn", "nazi", "twat", "chink", "fuk",
  ]
}
