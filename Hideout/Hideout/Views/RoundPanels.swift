import SwiftUI

struct Panel: View {
  let title: String
  let line: String

  var body: some View {
    VStack(spacing: 6) {
      Text(title).font(Map.title(22)).foregroundStyle(Map.ink)
      Text(line).font(Map.label(15)).foregroundStyle(Map.faded)
    }
    .multilineTextAlignment(.center)
    .fixedSize(horizontal: false, vertical: true)
    .frame(maxWidth: .infinity)
    .paperCard(14)
    .accessibilityElement(children: .combine)
  }
}

struct PlayerGrid: View {
  let room: Room
  let names: [String]
  var selected: String?
  var blocked: String?
  var size: CGFloat = 54
  var enabled = true
  let tap: (String) -> Void
  @Environment(\.dynamicTypeSize) private var typeSize

  var body: some View {
    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: typeSize.isAccessibilitySize ? 2 : 4), spacing: 10) {
      ForEach(names, id: \.self) { name in
        let on = selected == name
        let off = !enabled || blocked == name
        Button { tap(name) } label: {
          VStack(spacing: 3) {
            Marker(name: name, index: room.players.firstIndex(of: name) ?? 0, size: size)
            PlayerName(name == room.me ? "You" : name)
            if room.away.contains(name) {
              Text("Away").font(Map.label(11)).foregroundStyle(Map.faded)
            } else if blocked == name {
              Text("Just asked").font(Map.label(11)).foregroundStyle(Map.faded).lineLimit(1).minimumScaleFactor(0.6)
            }
          }
          .padding(.vertical, 12)
          .frame(maxWidth: .infinity)
          .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(on ? Map.sun : Map.paper.opacity(0.6)))
          .opacity(off && !on ? 0.5 : 1)
        }
        .buttonStyle(.plain)
        .disabled(off)
        .accessibilityLabel(name)
        .accessibilityAddTraits(on ? .isSelected : [])
      }
    }
  }
}

/// Whose question it is. Every question is answered with yes or no.
struct TurnPanel: View {
  @EnvironmentObject private var store: HideoutStore
  let room: Room

  private func name(_ player: String?) -> String { player == room.me ? "You" : player ?? "" }

  private var line: String {
    if let failed = room.failed, room.turn >= 0, recentFailure == failed.id {
      return "Not everyone agreed on \(failed.suspect). Questions carry on."
    }
    if let asked = room.asked {
      let who = asked == room.me ? "You" : asked
      if let id = room.questionID, let question = Conversation.question(id) {
        return room.owesAnswer ? "\(question.text) Answer yes or no." : "\(who) is answering: \(question.text)"
      }
      return room.asker == room.me ? "Ask \(asked) a yes or no question." : "\(name(room.asker)) is asking \(who) a yes or no question."
    }
    if let id = room.lastQuestion, let question = Conversation.question(id), let answerer = room.lastAnswerer, let yes = room.lastYes {
      let said = yes ? "Yes" : "No"
      return "\(answerer == room.me ? "You" : answerer) answered \(said) to “\(question.text)”"
    }
    guard let last = room.lastAsker else {
      return room.myTurn ? "Pick who to ask, then ask a yes or no question." : "Listen for the yes or no."
    }
    let asked = room.asker == room.me ? "you" : name(room.asker)
    if room.myTurn { return "\(name(last)) asked you. Answer yes or no, then pick who to ask." }
    if asked == "you" { return "\(name(last)) asked you. You answer, then ask next." }
    return "\(name(last)) asked \(asked). \(asked) answers, then asks next."
  }

  private var turnTitle: String {
    if room.myTurn { return "Your turn to ask" }
    if room.asker == room.me { return "You are asking" }
    return "\(name(room.asker)) is asking"
  }

  @State private var recentFailure: Int?

  var body: some View {
    VStack(spacing: 10) {
      Text(turnTitle)
        .font(Map.title(24)).foregroundStyle(Map.ink)
        .lineLimit(1).minimumScaleFactor(0.6)
      Text(line)
        .font(Map.label(15)).foregroundStyle(Map.ink)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .paperCard(10)
      ScrollView {
        if room.owesAnswer {
          HStack(spacing: 12) {
            Button("No") { store.answer(false) }.buttonStyle(KeyStyle.paper)
            Button("Yes") { store.answer(true) }.buttonStyle(KeyStyle())
          }
        } else if room.asker == room.me, room.asked != nil, room.questionID == nil {
          VStack(spacing: 6) {
            ForEach(Conversation.questions) { question in
              Button(question.text) { store.askQuestion(question) }
                .font(Map.label(15))
                .foregroundStyle(Map.ink)
                .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
                .padding(.horizontal, 10)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Map.sun.opacity(0.75)))
            }
          }
        } else if room.myTurn {
          PlayerGrid(room: room, names: room.suspects, blocked: room.lastAsker) { store.ask($0) }
        } else {
          PlayerGrid(room: room, names: room.players, selected: room.asked ?? room.asker, enabled: false) { _ in }
        }
      }
      .scrollBounceBehavior(.basedOnSize)
      if let asked = room.asked, room.away.contains(asked) {
        Button("Skip \(asked)'s answer") { store.skipTurn() }
          .buttonStyle(KeyStyle.paper)
      } else if let asker = room.asker, room.away.contains(asker) {
        Button("Skip \(asker)'s turn") { store.skipTurn() }
          .buttonStyle(KeyStyle.paper)
      }
    }
    .onChange(of: room.failed?.id, initial: true) { _, id in recentFailure = id }
    .onChange(of: room.turn) { _, _ in recentFailure = nil }
    .sensoryFeedback(.selection, trigger: room.turn)
  }
}

struct VotePanel: View {
  @EnvironmentObject private var store: HideoutStore
  let room: Room
  let vote: Accusation

  private var title: String {
    let by = vote.by == room.me ? "You think" : "\(vote.by) thinks"
    let who = vote.suspect == room.me ? "you are" : "\(vote.suspect) is"
    return "\(by) \(who) the spy"
  }

  private var status: String {
    if vote.suspect == room.me { return "You sit this vote out. One no keeps the round going." }
    if vote.by == room.me { return "Waiting for everyone else to agree." }
    if !room.mayVote { return "Your vote is in. Waiting for the others." }
    return room.finale ? "Talk it over, then vote. Everyone has to agree." : "Vote quietly. Everyone has to agree."
  }

  var body: some View {
    let voters = room.voters
    let done = voters.filter { vote.voted.contains($0) }.count
    ScrollView {
      VStack(spacing: 12) {
        Marker(name: vote.suspect, index: room.players.firstIndex(of: vote.suspect) ?? 0, size: 56)
        Panel(title: title, line: status)
        VoteDots(done: done, total: max(1, voters.count))
        if room.mayVote {
          HStack(spacing: 12) {
            Button("No") { store.vote(false) }.buttonStyle(KeyStyle.paper)
            Button("Yes") { store.vote(true) }.buttonStyle(KeyStyle())
          }
          .accessibilityElement(children: .contain)
        }
      }
    }
    .scrollBounceBehavior(.basedOnSize)
    .sensoryFeedback(.warning, trigger: vote.id)
  }
}

struct VoteDots: View {
  let done: Int
  let total: Int

  var body: some View {
    VStack(spacing: 4) {
      Text("\(min(done, total)) of \(total) votes in")
        .font(Map.label(14))
        .foregroundStyle(Map.ink)
      HStack(spacing: 6) {
        ForEach(0..<total, id: \.self) { index in
          Image(systemName: index < done ? "checkmark.circle.fill" : "circle.dashed")
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(index < done ? Color(hex: 0x3F8F4F) : Map.faded)
            .contentTransition(.symbolEffect(.replace))
        }
      }
    }
    .padding(.horizontal, 22)
    .padding(.vertical, 8)
    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Map.paper))
    .animation(.spring, value: done)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("\(done) of \(total) votes in")
  }
}

/// Practice swaps spoken questions for written ones.
struct PracticePanel: View {
  @EnvironmentObject private var store: HideoutStore
  let room: Room

  var body: some View {
    VStack(spacing: 8) {
      feed
      choices
    }
  }

  private func who(_ name: String) -> String { name == room.me ? "You" : name }

  private var feed: some View {
    ScrollViewReader { proxy in
      ScrollView {
        VStack(alignment: .leading, spacing: 8) {
          if store.conversation.isEmpty {
            Text("Questions are about to start…").foregroundStyle(Map.faded)
          }
          ForEach(store.conversation) { item in
            VStack(alignment: .leading, spacing: 2) {
              (Text("\(who(item.asker)) to \(item.answerer == room.me ? "you" : item.answerer): ").fontWeight(.black) + Text(item.question))
              Text(item.answer.map { "\(who(item.answerer)): \($0)" } ?? "Thinking…")
                .foregroundStyle(item.answer == nil ? Map.faded : Color(hex: 0x1F5F6E))
            }
            .foregroundStyle(Map.ink)
            .fixedSize(horizontal: false, vertical: true)
            .id(item.id)
          }
          if let failed = room.failed {
            Text("Not everyone agreed on \(failed.suspect).").foregroundStyle(Map.pinDark)
          }
        }
        .font(Map.body(14))
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .onChange(of: store.conversation) { _, list in
        if let last = list.last { withAnimation { proxy.scrollTo(last.id, anchor: .top) } }
      }
      .onAppear {
        if let last = store.conversation.last { proxy.scrollTo(last.id, anchor: .top) }
      }
    }
    .frame(minHeight: 70, maxHeight: .infinity)
    .paperCard(10)
  }

  @ViewBuilder private var choices: some View {
    switch store.prompt {
    case .ask(let target, let questions):
      list("Ask \(target)") {
        ForEach(questions) { question in
          choice(question.text) { store.practiceAsk(question) }
        }
      }
    case .answer(let from, let question):
      list("\(from) asks: \(question.text)") {
        HStack(spacing: 10) {
          Button("No") { store.practiceAnswer(false) }.buttonStyle(KeyStyle.paper)
          Button("Yes") { store.practiceAnswer(true) }.buttonStyle(KeyStyle())
        }
      }
    case .wait:
      EmptyView()
    case .choose:
      if room.myTurn {
        list("Who do you want to ask?") {
          ScrollView(.horizontal) {
            HStack(spacing: 8) {
              ForEach(room.questionTargets, id: \.self) { name in
                Button(name) { store.ask(name) }
                  .font(Map.label(15))
                  .foregroundStyle(Map.ink)
                  .padding(.horizontal, 14)
                  .frame(minHeight: 44)
                  .background(Capsule().fill(Map.sun))
                  .accessibilityLabel("Ask \(name)")
              }
            }
          }
          .scrollIndicators(.hidden)
        }
      }
    }
  }

  private func list<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(title).font(Map.label(15)).foregroundStyle(Map.ink)
        .fixedSize(horizontal: false, vertical: true)
      ViewThatFits(in: .vertical) {
        VStack(spacing: 6) { content() }
        ScrollView { VStack(spacing: 6) { content() } }
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .paperCard(10)
    .layoutPriority(1)
  }

  private func choice(_ text: String, _ action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Text(text)
        .font(Map.label(14))
        .foregroundStyle(Map.ink)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Map.sun.opacity(0.75)))
    }
    .buttonStyle(.plain)
  }
}
