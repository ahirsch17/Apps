import SwiftUI

/// The round itself: a face-down card, the clock, and one decision.
struct RoundView: View {
  @EnvironmentObject private var store: BluffLocationStore
  let room: Room

  @State private var cardUp = false
  @State private var pick: String?
  @State private var confirmLeave = false
  private let clock = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

  var body: some View {
    VStack(spacing: 14) {
      ZStack {
        HStack {
          LeaveButton { confirmLeave = true }
          Spacer()
        }
        TimelineView(.periodic(from: .now, by: 1)) { context in
          let left = max(0, Int((room.endsAt ?? context.date).timeIntervalSince(context.date).rounded(.up)))
          Text(String(format: "%d:%02d", left / 60, left % 60))
            .font(Map.title(30).monospacedDigit())
            .foregroundStyle(left <= 30 ? .white : Map.ink)
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
            .background(Capsule().fill(left <= 30 ? Map.pin : Map.sun))
            .accessibilityLabel("\(left / 60) minutes \(left % 60) seconds left")
        }
      }

      SecretCard(room: room, isUp: $cardUp)
        .frame(maxHeight: cardUp ? 230 : .infinity)

      if let starter = room.starter {
        Text(starter == room.me ? "You ask first" : "\(starter) asks first")
          .font(Map.label(16))
          .foregroundStyle(Map.ink)
          .padding(.horizontal, 16)
          .padding(.vertical, 7)
          .background(Capsule().fill(Map.paper))
      }

      // The two choices look different, so they stay hidden with the card.
      if cardUp {
        Group { if room.isSpy { placePicker } else { suspectPicker } }
          .transition(.move(edge: .bottom).combined(with: .opacity))
      }
    }
    .padding(.horizontal, 20)
    .padding(.top, 8)
    .padding(.bottom, 12)
    .frame(maxWidth: 520)
    .onReceive(clock) { _ in store.tick() }
    .confirmationDialog("Leave this game?", isPresented: $confirmLeave, titleVisibility: .visible) {
      Button("Leave", role: .destructive) { store.leave() }
    }
  }

  // MARK: Agents

  private var suspectPicker: some View {
    VStack(spacing: 12) {
      heading("Who's the spy?")
      ScrollView {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 14) {
          ForEach(room.suspects, id: \.self) { name in
            let on = (room.myVote ?? pick) == name
            Button { pick = name } label: {
              VStack(spacing: 4) {
                Marker(name: name, index: room.players.firstIndex(of: name) ?? 0, size: 58)
                PlayerName(name)
              }
              .padding(.vertical, 10)
              .frame(maxWidth: .infinity)
              .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(on ? Map.sun : Map.paper.opacity(0.7)))
              .scaleEffect(on ? 1.04 : 1)
            }
            .buttonStyle(.plain)
            .disabled(room.myVote != nil)
            .accessibilityAddTraits(on ? .isSelected : [])
          }
        }
        .padding(4)
        .animation(.spring(duration: 0.25, bounce: 0.4), value: pick)
      }
      .scrollBounceBehavior(.basedOnSize)

      if room.myVote != nil {
        VoteDots(done: room.voters.count, total: room.votesNeeded)
      } else {
        Button(pick.map { "Accuse \($0)" } ?? "Pick someone") {
          if let pick { store.accuse(pick) }
        }
        .buttonStyle(KeyStyle())
        .disabled(pick == nil)
      }
    }
    .sensoryFeedback(.selection, trigger: pick)
  }

  // MARK: Spy

  private var placePicker: some View {
    VStack(spacing: 12) {
      heading("Where are they?")
      ScrollView {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
          ForEach(room.locations, id: \.self) { name in
            let place = Place.named(name)
            let on = pick == name
            Button { pick = name } label: {
              VStack(spacing: 6) {
                Image(systemName: place.symbol).font(.system(size: 24, weight: .bold)).frame(height: 30)
                // One line per word at most, so a long word shrinks instead of breaking in two.
                Text(name)
                  .font(Map.label(13))
                  .lineLimit(name.contains(" ") ? 2 : 1)
                  .minimumScaleFactor(0.6)
                  .multilineTextAlignment(.center)
              }
              .foregroundStyle(on ? .white : Map.ink)
              .padding(6)
              .frame(maxWidth: .infinity, minHeight: 82)
              .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(on ? Color(hex: place.color) : Map.paper))
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(on ? .isSelected : [])
          }
        }
        .padding(2)
      }
      Button(pick.map { "Guess \($0)" } ?? "One guess only") {
        if let pick { store.guess(pick) }
      }
      .buttonStyle(KeyStyle())
      .lineLimit(1)
      .minimumScaleFactor(0.7)
      .disabled(pick == nil)
    }
    .sensoryFeedback(.selection, trigger: pick)
  }

  private func heading(_ text: String) -> some View {
    Text(text).font(Map.title(24)).foregroundStyle(Map.ink)
  }
}

/// Face down until tapped, so nobody nearby reads it by accident.
struct SecretCard: View {
  let room: Room
  @Binding var isUp: Bool

  var body: some View {
    Button { withAnimation(.spring(duration: 0.5, bounce: 0.25)) { isUp.toggle() } } label: {
      ZStack {
        back.opacity(isUp ? 0 : 1)
        front.rotation3DEffect(.degrees(180), axis: (0, 1, 0)).opacity(isUp ? 1 : 0)
      }
      .rotation3DEffect(.degrees(isUp ? 180 : 0), axis: (0, 1, 0), perspective: 0.4)
    }
    .buttonStyle(.plain)
    .sensoryFeedback(.impact, trigger: isUp)
    .accessibilityLabel(isUp ? (room.isSpy ? "You are the spy" : room.location ?? "") : "Your secret card. Tap to look.")
  }

  private var back: some View {
    RoundedRectangle(cornerRadius: 26, style: .continuous)
      .fill(Map.ink)
      .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Map.sun, style: StrokeStyle(lineWidth: 2.5, dash: [9, 6])).padding(12))
      .overlay {
        VStack(spacing: 10) {
          Image(systemName: "hand.tap.fill").font(.system(size: 44)).foregroundStyle(Map.sun)
          Text("Tap to peek or hide").font(Map.title(22)).foregroundStyle(.white)
        }
      }
  }

  @ViewBuilder private var front: some View {
    if room.isSpy {
      Color.clear
        .overlay { DisguiseScene() }
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(alignment: .bottomLeading) { caption("You're the spy", Map.pin) }
    } else {
      PostcardView(name: room.location ?? "")
    }
  }

  private func caption(_ text: String, _ color: Color) -> some View {
    Text(text)
      .font(Map.title(24))
      .foregroundStyle(.white)
      .padding(.horizontal, 16)
      .padding(.vertical, 8)
      .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(color))
      .padding(14)
  }
}

struct PostcardView: View {
  let name: String

  var body: some View {
    let place = Place.named(name)
    let color = Color(hex: place.color)
    RoundedRectangle(cornerRadius: 26, style: .continuous)
      .fill(.white)
      .overlay {
        ZStack {
          color
          // Sun rays behind the picture, like an old travel poster.
          GeometryReader { geo in
            Path { path in
              let center = CGPoint(x: geo.size.width / 2, y: geo.size.height * 0.95)
              for i in stride(from: 0, to: 12, by: 2) {
                path.move(to: center)
                for edge in [i, i + 1] {
                  let angle = Double.pi + Double(edge) * .pi / 12
                  path.addLine(to: CGPoint(x: center.x + cos(angle) * 600, y: center.y + sin(angle) * 600))
                }
                path.closeSubpath()
              }
            }
            .fill(.white.opacity(0.13))
          }
          VStack(spacing: 8) {
            Image(systemName: place.symbol).font(.system(size: 78, weight: .bold)).frame(height: 96)
            Text(name)
              .font(Map.title(30))
              .lineLimit(1)
              .minimumScaleFactor(0.6)
              .padding(.horizontal, 14)
          }
          .foregroundStyle(.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .padding(9)
      }
      .shadow(color: Map.ink.opacity(0.2), radius: 0, y: 4)
  }
}

struct VoteDots: View {
  let done: Int
  let total: Int

  var body: some View {
    HStack(spacing: 8) {
      ForEach(0..<total, id: \.self) { index in
        Image(systemName: index < done ? "checkmark.circle.fill" : "circle.dashed")
          .font(.system(size: 26, weight: .bold))
          .foregroundStyle(index < done ? Color(hex: 0x3F8F4F) : Map.faded)
          .contentTransition(.symbolEffect(.replace))
      }
    }
    .frame(minHeight: 58)
    .padding(.horizontal, 22)
    .background(Capsule().fill(Map.paper))
    .animation(.spring, value: done)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("\(done) of \(total) votes in")
  }
}
