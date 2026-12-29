import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    line("Five to ten people share one phone. Most are Wardens. A few are Shadows, and one Shadow is the Mask.")
                    line("Each person looks at their seat alone. Shadows know each other and know the Mask. In a game of seven or more, the Mask does not know the Shadows.")
                    line("The president nominates a clerk. Everyone votes yes or no in private. A majority seats them.")
                    line("If the vote passes, the president looks at three cards, sets one aside, and the clerk enacts one of the other two.")
                    line("Wardens win with five open cards, or by removing the Mask. Shadows win with six closed cards, or if the Mask is elected clerk after three closed cards.")
                    line("Three failed votes in a row enact the top card, with no power. After five closed cards, the clerk may ask to set both cards aside.")
                    line("Some closed cards give the president a power: check a seal, read the next cards, name the next president, or remove someone.")
                }
                .padding(20)
            }
            .background(Theme.room)
            .navigationTitle("How to play")
            .toolbar { Button("Done") { dismiss() } }
        }
    }

    private func line(_ text: String) -> some View {
        Text(text).font(Theme.body(17)).lineSpacing(4).foregroundStyle(Theme.paper)
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var page: LegalPage?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(Legal.name) does not collect, store on a server, share, or sell personal information. It has no accounts, ads, analytics, or tracking.")
                    Text("Names you type stay on this phone for the current game. They are not sent anywhere.")
                    Button("Terms of Use") { page = .terms }.foregroundStyle(Theme.gold)
                    Button("Privacy Policy") { page = .privacy }.foregroundStyle(Theme.gold)
                    Link("Support", destination: Legal.supportURL)
                    Link("Apple standard license", destination: Legal.eulaURL)
                    Text("Questions: contact@hirschengineering.dev")
                    Text("Hirsch Engineering, LLC")
                }
                .font(Theme.body(17))
                .foregroundStyle(Theme.paper)
                .padding(20)
            }
            .background(Theme.room)
            .navigationTitle("About & Privacy")
            .toolbar { Button("Done") { dismiss() } }
            .sheet(item: $page) { LegalSheet(page: $0) }
        }
    }
}
