import SwiftUI

/// The privacy policy shown in the app. It is bundled, so it can be read offline.
enum PrivacyPolicy {
  static let title = "Hideout Privacy Policy"
  static let effective = "Effective December 28, 2026"
  static let privacyURL = URL(string: "https://hirschengineering.dev/apps/hideout/privacy.html")!
  static let supportURL = URL(string: "https://hirschengineering.dev/apps/hideout/support.html")!
  static let termsURL = URL(string: "https://hirschengineering.dev/apps/hideout/terms.html")!
  static let eulaURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
  static let email = "contact@hirschengineering.dev"

  static let sections: [(heading: String, body: String)] = [
    ("Who we are",
     "Hideout is made by Hirsch Engineering, LLC. This policy explains what happens to information when you use the Hideout app."),
    ("We don't collect your data",
     "Hideout has no accounts, no ads, no analytics, and no tracking. Hirsch Engineering, LLC does not collect, receive, sell, or share any personal information from the app. Games do not use an internet server."),
    ("Player names",
     "The name you type is saved on your iPhone so you don't have to type it again. When you host or join a game, your name is sent directly to the other nearby iPhones in that game and shown to those players. It stays in the memory of those phones only while the game is open and is discarded when the game ends. In practice mode, your name stays on your iPhone."),
    ("Nearby connections",
     "Hideout uses Apple's Multipeer Connectivity to link nearby iPhones over Wi-Fi and Bluetooth. iOS may ask for Local Network access for this. Game messages, such as names, votes, and guesses, travel directly between the players' phones over an encrypted connection. While a game is open, the host's phone broadcasts a random identifier and a fingerprint of the game code so other players can find it. Hideout does not use your location."),
    ("Sharing a game code",
     "If you choose Share code, iOS passes the code to the app you pick. That app's own privacy practices apply."),
    ("Links",
     "Opening the online privacy policy, the support page, or the license agreement opens a web page in your browser. The websites you visit may record standard technical information, such as your IP address."),
    ("Children",
     "Hideout does not knowingly collect personal information from anyone, including children."),
    ("Your choices",
     "You can change your saved name on the main menu at any time. Deleting Hideout removes it from your iPhone. You can turn off Local Network access in the iOS Settings app."),
    ("Changes",
     "If this policy changes, we will update it in the app and on our website and revise the effective date."),
    ("Contact",
     "Questions about privacy can be sent to Hirsch Engineering, LLC at contact@hirschengineering.dev."),
  ]
}

/// Terms shown in the app, so they can be read without a network.
enum TermsOfUse {
  static let title = "Hideout Terms of Use"
  static let sections: [(heading: String, body: String)] = [
    ("Agreement", "These terms are between you and Hirsch Engineering, LLC. If you do not agree, do not use Hideout. If you downloaded Hideout from the App Store, Apple’s standard license also applies. The Hideout privacy policy is part of these terms."),
    ("The game", "Hideout is a free party game for 3 to 8 people. Games run between nearby iPhones. We do not watch games or moderate what players say."),
    ("Players", "You are responsible for the name you type and for how you treat other players. Do not use Hideout to harass anyone."),
    ("Our content", "Hideout’s places, questions, code, and design belong to Hirsch Engineering, LLC. The places and questions were written for this game. Hideout is not affiliated with any other party game. We give you a personal license to use the app. Do not copy, modify, reverse engineer, or resell it."),
    ("No warranty", "Hideout is provided as is. A nearby game needs the host’s phone to stay open."),
    ("Limit of liability", "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for a dispute between players or for indirect damages. While Hideout is free, our total liability for a claim about Hideout is zero, except where the law does not allow that limit."),
    ("Contact", "Hirsch Engineering, LLC · contact@hirschengineering.dev"),
  ]
}

struct PrivacyView: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        VStack(alignment: .leading, spacing: 4) {
          Text(PrivacyPolicy.title)
            .font(Map.title(28))
            .foregroundStyle(Map.ink)
            .accessibilityAddTraits(.isHeader)
          Text(PrivacyPolicy.effective)
            .font(Map.label(14))
            .foregroundStyle(Map.faded)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .paperCard()

        VStack(alignment: .leading, spacing: 16) {
          ForEach(PrivacyPolicy.sections, id: \.heading) { section in
            VStack(alignment: .leading, spacing: 4) {
              Text(section.heading)
                .font(Map.title(18))
                .foregroundStyle(Map.ink)
                .accessibilityAddTraits(.isHeader)
              Text(section.body)
                .font(Map.body())
                .foregroundStyle(Map.ink)
                .textSelection(.enabled)
            }
            .fixedSize(horizontal: false, vertical: true)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .paperCard()

        VStack(alignment: .leading, spacing: 14) {
          Text(TermsOfUse.title)
            .font(Map.title(26))
            .foregroundStyle(Map.ink)
            .accessibilityAddTraits(.isHeader)
          ForEach(TermsOfUse.sections, id: \.heading) { section in
            VStack(alignment: .leading, spacing: 5) {
              Text(section.heading)
                .font(Map.label(15))
                .foregroundStyle(Map.ink)
                .accessibilityAddTraits(.isHeader)
              Text(section.body)
                .font(Map.body())
                .foregroundStyle(Map.ink)
                .textSelection(.enabled)
            }
            .fixedSize(horizontal: false, vertical: true)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .paperCard()

        VStack(alignment: .leading, spacing: 0) {
          link("Privacy policy online", "safari", PrivacyPolicy.privacyURL)
          Divider()
          link("Support", "lifepreserver", PrivacyPolicy.supportURL)
          Divider()
          link("Terms of use", "doc.text", PrivacyPolicy.termsURL)
          Divider()
          link("Email support", "envelope", URL(string: "mailto:\(PrivacyPolicy.email)")!)
          Divider()
          link("License agreement (Apple standard EULA)", "doc.text", PrivacyPolicy.eulaURL)
        }
        .paperCard(14)

        Button("Done") { dismiss() }.buttonStyle(KeyStyle())
      }
      .padding(20)
      .frame(maxWidth: 560)
      .frame(maxWidth: .infinity)
    }
    .background(MapBackground())
    .presentationDragIndicator(.visible)
  }

  private func link(_ title: String, _ symbol: String, _ url: URL) -> some View {
    Link(destination: url) {
      HStack(spacing: 12) {
        Image(systemName: symbol).frame(width: 24).accessibilityHidden(true)
        Text(title).font(Map.label(15)).multilineTextAlignment(.leading)
        Spacer(minLength: 0)
        Image(systemName: "arrow.up.right").font(.footnote.bold()).accessibilityHidden(true)
      }
      .foregroundStyle(Map.ink)
      .padding(.vertical, 8)
      .frame(minHeight: 44)
      .contentShape(Rectangle())
    }
  }
}
