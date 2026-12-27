import SwiftUI

struct ResultView: View {
  @EnvironmentObject private var store: BluffLocationStore
  let room: Room
  @State private var landed = false

  private var won: Bool? { room.outcome?.spyWins.map { $0 == room.isSpy } }

  var body: some View {
    VStack(spacing: 18) {
      Text(headline)
        .font(Map.title(46))
        .foregroundStyle(won == true ? Map.ink : .white)
        .padding(.horizontal, 26)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(won == true ? Map.sun : Map.ink))
        .rotationEffect(.degrees(landed ? -3 : 8))
        .scaleEffect(landed ? 1 : 1.6)
        .padding(.top, 24)

      Text(detail)
        .font(Map.label(19))
        .foregroundStyle(Map.ink)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Map.paper))

      if let place = room.location { PostcardView(name: place).frame(height: 210) }

      if let spy = room.spy {
        HStack(spacing: 14) {
          Marker(name: spy, index: room.players.firstIndex(of: spy) ?? 7, size: 56)
          VStack(alignment: .leading, spacing: 0) {
            Text("The spy").font(Map.label(15)).foregroundStyle(Map.faded)
            Text(spy == room.me ? "You" : spy).font(Map.title(28)).foregroundStyle(Map.ink)
          }
          Spacer()
        }
        .paperCard(14)
        .accessibilityElement(children: .combine)
      }

      Spacer(minLength: 0)

      if let message = store.message {
        Text(message).font(Map.label(15)).foregroundStyle(Map.pinDark)
      }
      if room.isHost {
        Button(room.canStart ? "Play again" : "Need three players") { store.start() }
          .buttonStyle(KeyStyle())
          .disabled(!room.canStart)
      } else {
        Text("\(room.host ?? "The host") starts the next one")
          .font(Map.label(16))
          .foregroundStyle(Map.ink)
          .padding(.horizontal, 16)
          .padding(.vertical, 8)
          .background(Capsule().fill(Map.paper))
      }
      Button("Leave") { store.leave() }.buttonStyle(KeyStyle.paper)
    }
    .padding(20)
    .frame(maxWidth: 520)
    .onAppear { withAnimation(.spring(duration: 0.5, bounce: 0.45)) { landed = true } }
    .sensoryFeedback(won == false ? .error : .success, trigger: landed)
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
    case .spyCaught: return room.isSpy ? "They caught you." : "You caught \(room.spy ?? "the spy")."
    case .wrongPerson(let name): return name == room.me ? "They accused you. Wrong!" : "\(name) wasn't the spy."
    case .tie: return "The vote was tied, so the spy got away."
    case .spyGuessed: return "\(spy) worked out the place."
    case .spyMissed(let place): return "\(spy) guessed \(place)."
    case .timeUp: return "Time ran out. The spy got away."
    case .spyLeft: return "The spy left the game."
    case .missed: return "It ended while you were offline."
    case .stopped, .none: return "The round was stopped."
    }
  }
}
