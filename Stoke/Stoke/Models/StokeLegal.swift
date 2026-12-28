import Foundation

/// The rules Stoke asks people to accept, and where to read them.
enum StokeLegal {
    static let minimumAge = 18
    static let ages = minimumAge...99

    static func allows(age: Int) -> Bool { ages.contains(age) }

    static let privacyURL = URL(string: "https://alexis-hirsch.onrender.com/apps/stoke/privacy.html")!
    static let supportURL = URL(string: "https://alexis-hirsch.onrender.com/apps/stoke/support.html")!
    static let contactEmail = "contact@hirschengineering.dev"

    static let ageRequirement = "Stoke is for adults 18 and older."
    static let healthKitNote = "Stoke uses HealthKit to read your activity from Apple Health. Your Health data stays on your device and is never used for ads."
    static let trademarkNote = "Device names are used only to describe compatibility. Stoke is not affiliated with or endorsed by Apple, Garmin, Whoop, Hume, or Polar."
}

/// A legal document bundled with the app, so it can be read offline.
enum LegalDocument: String, CaseIterable, Identifiable {
    case privacy = "PRIVACY_POLICY"
    case terms = "TERMS_OF_SERVICE"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .privacy: "Privacy Policy"
        case .terms: "Terms of Service"
        }
    }

    func text(in bundle: Bundle = .main) -> String? {
        bundle.url(forResource: rawValue, withExtension: "md").flatMap { try? String(contentsOf: $0, encoding: .utf8) }
    }

    enum Block: Equatable {
        case title(String), heading(String), paragraph(String), bullet(String)
    }

    static func blocks(_ markdown: String) -> [Block] {
        markdown.split(whereSeparator: \.isNewline).compactMap { line in
            let line = line.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { return nil }
            if line.hasPrefix("## ") { return .heading(String(line.dropFirst(3))) }
            if line.hasPrefix("# ") { return .title(String(line.dropFirst(2))) }
            if line.hasPrefix("- ") { return .bullet(String(line.dropFirst(2))) }
            return .paragraph(line)
        }
    }
}
