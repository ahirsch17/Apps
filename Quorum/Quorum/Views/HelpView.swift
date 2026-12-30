import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    line("Masknight is for 5 to 10 people sharing one phone. Everyone is on one of two teams, and most people do not know who is on which team.")
                    line("The larger team is the Wardens. The smaller team is the Shadows. One Shadow is the Mask, the leader of that team.")
                    role("Warden", "Warden", "You are on the larger team. You do not learn anyone else's team. Your team wants five Open cards played, or the Mask removed from the game.")
                    role("Shadow", "Shadow", "You are on the smaller team. You see the names of the other Shadows and the Mask. Your team wants six Closed cards played.")
                    role("Mask", "Mask", "You lead the Shadows. With 5 or 6 players, you see the Shadows. With 7 or more, you do not. If three Closed cards are already played and the table elects you as clerk, the Shadows win.")
                    heading("What happens in a round")
                    line("1. Each person looks at their team alone, hides it, and passes the phone.")
                    line("2. One person is president for that round. The president picks another person to be clerk. The clerk is the president's partner for this round. The last president and last clerk cannot be picked again, except in a game of 5, where only the last clerk is blocked.")
                    line("3. The phone goes around. Each person votes Yes or No, in private, on that pair. A Yes means you want them to handle the next card.")
                    line("4. If more than half vote Yes, the pair is elected. If not, the next person becomes president and the table tries again.")
                    line("5. If the vote passes, the president looks at three cards alone and sets one aside. The clerk then plays one of the other two. The leftover card is thrown away. The table does not see the cards that were thrown away.")
                    line("6. An Open card is the green card. It helps the Wardens. A Closed card is the red card. It helps the Shadows. The phone keeps a count of both.")
                    heading("When a vote fails")
                    line("If three votes fail in a row, the top card is played and nobody gets a special action. The failed-vote count then starts over.")
                    heading("Special actions")
                    line("Some Closed cards let the president do one thing, alone, before the next round:")
                    line("Look at one person's team. The phone says Warden or Shadow. It does not say whether that person is the Mask.")
                    line("Look at the next three cards, in order.")
                    line("Pick who will be president for the next vote.")
                    line("Remove one person from the game. If that person is the Mask, the Wardens win.")
                    line("After five Closed cards have been played, the clerk may ask to throw both cards away. The president can agree or refuse. If they agree, that counts as a failed vote.")
                    heading("How the game ends")
                    line("Wardens win when 5 Open cards have been played, or when the Mask is removed.")
                    line("Shadows win when 6 Closed cards have been played, or when the Mask is elected clerk after 3 Closed cards have already been played.")
                    line("At the end, every team is shown.")
                }
                .padding(20)
            }
            .background(Theme.room)
            .navigationTitle("How to play")
            .toolbar { Button("Done") { dismiss() } }
        }
    }

    private func heading(_ text: String) -> some View {
        Text(text).font(Theme.strong(20)).foregroundStyle(Theme.gold)
    }

    private func line(_ text: String) -> some View {
        Text(text).font(Theme.body(17)).lineSpacing(4).foregroundStyle(Theme.paper).fixedSize(horizontal: false, vertical: true)
    }

    private func role(_ image: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(image)
                .resizable()
                .scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(Theme.strong(18)).foregroundStyle(Theme.paper)
                line(detail)
            }
        }
        .accessibilityElement(children: .combine)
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
