import SwiftUI

struct ResultView: View {
  @EnvironmentObject private var store: HideoutStore
  let room: Room
  @State private var landed = false

  private var won: Bool? { room.outcome?.spyWins.map { $0 == room.isSpy } }

  @State private var confirmLeave = false
  @State private var removing: String?

  var body: some View {
    FittingScreen(spacing: 12) {
      Text(headline)
        .font(Map.title(46))
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .foregroundStyle(won == true ? Map.ink : .white)
        .padding(.horizontal, 26)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(won == true ? Map.sun : Map.ink))
        .rotationEffect(.degrees(landed ? -3 : 8))
        .scaleEffect(landed ? 1 : 1.6)
        .padding(.top, 4)
        .accessibilityAddTraits(.isHeader)

      Text(detail)
        .font(Map.label(19))
        .foregroundStyle(Map.ink)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Map.paper))

      if let place = room.location {
        PostcardView(name: place)
          .frame(height: 104)
          .accessibilityElement(children: .ignore)
          .accessibilityLabel("The place was \(place)")
      }

      if let spy = room.spy {
        HStack(spacing: 14) {
          Marker(name: spy, index: room.players.firstIndex(of: spy) ?? 7, size: 56)
          VStack(alignment: .leading, spacing: 0) {
            Text("The spy").font(Map.label(15)).foregroundStyle(Map.faded)
            Text(spy == room.me ? "You" : spy).font(Map.title(28)).foregroundStyle(Map.ink)
              .lineLimit(1).minimumScaleFactor(0.6)
          }
          Spacer()
        }
        .paperCard(14)
        .accessibilityElement(children: .combine)
      }

      Scoreboard(room: room)

      if !store.isPractice {
        HStack {
          Text("\(room.players.count) players · Code \(room.code.uppercased())")
            .font(Map.label(14))
            .foregroundStyle(Map.ink)
          if room.isHost, room.players.count > 1 {
            Menu {
              ForEach(room.suspects, id: \.self) { name in
                Button("Remove \(name)", role: .destructive) { removing = name }
              }
            } label: {
              Image(systemName: "person.crop.circle.badge.minus")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Map.ink)
                .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Remove a player")
          }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .background(Capsule().fill(Map.paper))
      }

      Spacer(minLength: 0)
    } footer: {
      if let message = store.message {
        Notice(text: message, settings: store.suggestsSettings)
      }
      if !store.isPractice {
        RoundLengthControl(minutes: room.minutes, editable: room.isHost)
      }
      if room.isHost {
        Button(!room.canStart ? "Need three players" : room.matchOver ? "New game" : "Next round") { store.start() }
          .buttonStyle(KeyStyle())
          .disabled(!room.canStart)
          .accessibilityHint(room.matchOver ? "Starts a fresh game with the same players" : "Starts another round with the same players")
      } else {
        Text(room.matchOver ? "\(room.host ?? "The host") can start a new game" : "\(room.host ?? "The host") starts the next round")
          .font(Map.label(16))
          .foregroundStyle(Map.ink)
          .multilineTextAlignment(.center)
          .padding(.horizontal, 16)
          .padding(.vertical, 8)
          .background(Capsule().fill(Map.paper))
      }
      Button("Leave") {
        if room.isHost, room.players.count > 1, !store.isPractice { confirmLeave = true } else { store.leave() }
      }
      .buttonStyle(KeyStyle.paper)
    }
    .onAppear { withAnimation(.spring(duration: 0.5, bounce: 0.45)) { landed = true } }
    .sensoryFeedback(won == false ? .error : .success, trigger: landed)
    .removePlayerDialog($removing)
    .confirmationDialog("End this game for everyone?", isPresented: $confirmLeave, titleVisibility: .visible) {
      Button("End game", role: .destructive) { store.leave() }
    }
  }

  private var headline: String {
    switch won {
    case .some(true): return "You win!"
    case .some(false): return "You lose"
    case .none: return "Round over"
    }
  }

  private var detail: String {
    let spy = room.isSpy ? "You" : (room.spy ?? "The spy")
    switch room.outcome {
    case .spyCaught:
      if room.isSpy { return "\(room.accuser ?? "The table") caught you." }
      return room.accuser == room.me ? "Your accusation caught \(room.spy ?? "the spy")." : "\(room.accuser ?? "The table") caught \(room.spy ?? "the spy")."
    case .wrongPerson(let name): return name == room.me ? "They accused you. Wrong!" : "\(name) wasn't the spy."
    case .spyGuessed: return "\(spy) worked out the place."
    case .spyMissed(let place): return place.isEmpty ? "\(spy) stepped forward but never guessed." : "\(spy) guessed \(place)."
    case .timeUp: return "Nobody was agreed on. The spy got away."
    case .spyLeft: return "The spy left the game."
    case .missed: return "It ended while you were offline."
    case .stopped, .none: return "The round was stopped."
    }
  }
}

struct Scoreboard: View {
  let room: Room

  private var rows: [(name: String, score: Int)] {
    room.scores.map { (name: $0.key, score: $0.value) }.sorted { ($0.score, $1.name) > ($1.score, $0.name) }
  }

  private var title: String {
    guard room.matchOver else {
      if room.outcome?.spyWins == nil { return "\(room.matchRound) of \(room.settings.rounds) rounds played" }
      return "Round \(room.matchRound) of \(room.settings.rounds)"
    }
    let leaders = room.leaders.map { $0 == room.me ? "You" : $0 }
    if leaders.count > 1 { return "Final tie: \(leaders.formatted(.list(type: .and)))" }
    return leaders.first == "You" ? "You won the game!" : "\(leaders.first ?? "Nobody") won the game"
  }

  var body: some View {
    if !room.scores.isEmpty {
      VStack(spacing: 6) {
        Text(title).font(Map.title(19)).foregroundStyle(Map.ink)
          .multilineTextAlignment(.center)
          .accessibilityAddTraits(.isHeader)
        ForEach(rows, id: \.name) { row in
          HStack {
            Text(row.name == room.me ? "You" : row.name).lineLimit(1)
            Spacer()
            if let gain = room.earned[row.name], gain > 0 {
              Text("+\(gain)").foregroundStyle(Color(hex: 0x2F7039))
            }
            Text("\(row.score)").monospacedDigit().frame(minWidth: 28, alignment: .trailing)
          }
          .font(Map.label(15))
          .foregroundStyle(Map.ink)
          .accessibilityElement(children: .ignore)
          .accessibilityLabel("\(row.name): \(row.score) \(row.score == 1 ? "point" : "points")")
        }
      }
      .frame(maxWidth: .infinity)
      .paperCard(12)
    }
  }
}
