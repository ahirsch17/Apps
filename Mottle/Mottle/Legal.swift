import SwiftUI

enum Legal {
    static let name = "Mottle"
    static let acceptedKey = "mottle.acceptedLegal"
    static let version = "2026-12-31"
    static let privacyURL = URL(string: "https://hirschengineering.dev/apps/mottle/privacy.html")!
    static let termsURL = URL(string: "https://hirschengineering.dev/apps/mottle/terms.html")!
    static let supportURL = URL(string: "https://hirschengineering.dev/apps/mottle/support.html")!
    static let eulaURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    static var accepted: Bool {
        get { UserDefaults.standard.string(forKey: acceptedKey) == version }
        set { UserDefaults.standard.set(newValue ? version : "", forKey: acceptedKey) }
    }
}

struct AgreementView: View {
    var onAgree: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Text("Mottle")
                .font(.system(size: 40, weight: .semibold, design: .serif))
                .foregroundStyle(Theme.ink)
            Text("Release animals from their pens and clear each picture from the outside in. Progress stays on this phone. The game does not collect personal information.")
                .font(.system(size: 18))
                .foregroundStyle(Theme.mute)
            Text("Tap I agree to accept the Terms of Use and the Privacy Policy. If you do not agree, do not use Mottle.")
                .font(.system(size: 16))
                .foregroundStyle(Theme.mute)
            HStack(spacing: 16) {
                Link("Privacy", destination: Legal.privacyURL)
                Link("Terms", destination: Legal.termsURL)
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Theme.accent)
            Button("I agree") {
                Legal.accepted = true
                onAgree()
            }
            .buttonStyle(ClothButton())
            Spacer()
        }
        .padding(24)
    }
}

struct ClothButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.accent.opacity(configuration.isPressed ? 0.75 : 1))
            .foregroundStyle(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
