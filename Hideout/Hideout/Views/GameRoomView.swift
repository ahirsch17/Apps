import SwiftUI

/// The round itself: a face-down card, the clock, and one decision.
struct RoundView: View {
  @EnvironmentObject private var store: HideoutStore
  let room: Room

  @State private var cardUp = false
  @State private var pick: String?
  @State private var confirmLeave = false
  @State private var guessed = false
  @Environment(\.dynamicTypeSize) private var typeSize
  @Environment(\.scenePhase) private var phase
  private let clock = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

  var body: some View {
    GeometryReader { geo in
      content(compact: geo.size.height < 700 || typeSize.isAccessibilitySize)
        .frame(width: geo.size.width, height: geo.size.height)
    }
  }

  private func content(compact: Bool) -> some View {
    VStack(spacing: compact ? 8 : 14) {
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
        .frame(minHeight: cardUp ? (room.isSpy ? 64 : 96) : 160,
               maxHeight: cardUp ? (room.isSpy ? (compact ? 76 : 92) : (compact || store.isPractice ? 130 : 210)) : .infinity)

      if let starter = room.starter, !(cardUp && (compact || store.isPractice || room.isSpy)) {
        Text(starter == room.me ? "You ask first" : "\(starter) asks first")
          .font(Map.label(16))
          .foregroundStyle(Map.ink)
          .padding(.horizontal, 16)
          .padding(.vertical, 7)
          .background(Capsule().fill(Map.paper))
      }

      if store.isPractice { ClueFeed(clues: store.clues, height: compact ? 70 : 96) }

      if let message = store.message { Notice(text: message) }

      // The two choices look different, so they stay hidden with the card.
      if cardUp {
        Group { if room.isSpy { placePicker } else { suspectPicker } }
          .layoutPriority(1)
          .transition(.move(edge: .bottom).combined(with: .opacity))
      } else {
        Text(room.myVote == nil ? "Ask questions out loud. Tap your card when you're ready to decide." : "Your vote is in. Tap your card to see how many have voted.")
          .font(Map.label(14))
          .foregroundStyle(Map.ink)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity)
          .paperCard(12)
      }
    }
    .padding(.horizontal, 20)
    .padding(.top, 8)
    .padding(.bottom, 12)
    .frame(maxWidth: 520)
    .onReceive(clock) { _ in store.tick() }
    .onChange(of: phase) { _, now in if now != .active { cardUp = false } }
    .onChange(of: room.myVote) { _, vote in if vote == nil { pick = nil } }
    .onChange(of: store.message) { _, message in if message != nil { guessed = false } }
    .onAppear {
      #if DEBUG
      if Demo.cardUp { cardUp = true; pick = Demo.pick }
      #endif
    }
    .confirmationDialog(endsForAll ? "End this game for everyone?" : "Leave this game?", isPresented: $confirmLeave, titleVisibility: .visible) {
      Button(endsForAll ? "End game" : "Leave", role: .destructive) { store.leave() }
    }
  }

  private var endsForAll: Bool { room.isHost && !store.isPractice }
  private var columns: Int { typeSize.isAccessibilitySize ? 2 : 3 }
  /// Five columns keeps every place on one screen, so the spy never has to scroll.
  private var placeColumns: Int { typeSize.isAccessibilitySize ? 2 : 5 }

  // MARK: Agents

  private var suspectPicker: some View {
    VStack(spacing: 12) {
      heading("Who's the spy?")
      ScrollView {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: columns), spacing: 14) {
          ForEach(room.suspects, id: \.self) { name in
            let on = (room.myVote ?? pick) == name
            Button { pick = name } label: {
              VStack(spacing: 4) {
                Marker(name: name, index: room.players.firstIndex(of: name) ?? 0, size: 50)
                PlayerName(name)
                if room.away.contains(name) {
                  Text("Away").font(Map.label(12)).foregroundStyle(Map.faded)
                }
              }
              .padding(.vertical, 8)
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
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .disabled(pick == nil || !room.suspects.contains(pick ?? ""))
      }
    }
    .sensoryFeedback(.selection, trigger: pick)
  }

  // MARK: Spy

  private var placePicker: some View {
    VStack(spacing: 8) {
      heading("Where are they?")
      let places = LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: placeColumns), spacing: 6) {
        ForEach(room.locations, id: \.self) { name in
          let place = Place.named(name)
          let on = pick == name
          Button { pick = name } label: {
            VStack(spacing: 2) {
              Image(systemName: place.symbol).font(.system(size: 15, weight: .bold)).frame(height: 18)
              Text(name)
                .font(Map.label(11))
                .lineLimit(2)
                .minimumScaleFactor(0.55)
                .multilineTextAlignment(.center)
            }
            .foregroundStyle(on ? .white : Map.ink)
            .padding(.horizontal, 2)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(on ? Color(hex: place.color) : Map.paper))
          }
          .buttonStyle(.plain)
          .accessibilityLabel(name)
          .accessibilityAddTraits(on ? .isSelected : [])
        }
      }
      // Large text still needs a scroll. Everyone else sees the whole list at once.
      if typeSize.isAccessibilitySize {
        ScrollView { places.padding(2) }.scrollBounceBehavior(.basedOnSize)
      } else {
        places
      }
      Button(pick.map { "Guess \($0)" } ?? "One guess only") {
        if let pick {
          guessed = store.isConnected
          store.guess(pick)
        }
      }
      .buttonStyle(KeyStyle())
      .lineLimit(1)
      .minimumScaleFactor(0.6)
      .disabled(pick == nil || guessed)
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
          Text("Tap to peek").font(Map.title(22)).foregroundStyle(.white)
          Text("Keep it to yourself").font(Map.label(15)).foregroundStyle(.white.opacity(0.8))
        }
        .multilineTextAlignment(.center)
        .padding(20)
      }
  }

  @ViewBuilder private var front: some View {
    if room.isSpy {
      GeometryReader { geo in
        HStack(spacing: 12) {
          Image("SpyPin").resizable().scaledToFit()
            .frame(height: geo.size.height * 0.82)
          VStack(alignment: .leading, spacing: 4) {
            Text("You're the spy")
              .font(Map.title(min(28, geo.size.height * 0.2)))
              .foregroundStyle(Map.pinDark)
            Text("Blend in and find the place.")
              .font(Map.label(min(15, geo.size.height * 0.12)))
              .foregroundStyle(Map.ink)
          }
          .minimumScaleFactor(0.6)
          Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .frame(width: geo.size.width, height: geo.size.height)
      }
      .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Map.land))
      .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(Map.pin, lineWidth: 6))
    } else {
      PostcardView(name: room.location ?? "")
    }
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
          GeometryReader { geo in
            let icon = min(78, geo.size.height * 0.4)
            VStack(spacing: 6) {
              Image(systemName: place.symbol).font(.system(size: icon, weight: .bold)).frame(height: icon * 1.2)
              Text(name)
                .font(Map.title(min(30, geo.size.height * 0.2)))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, 14)
            }
            .foregroundStyle(.white)
            .frame(width: geo.size.width, height: geo.size.height)
          }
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
    VStack(spacing: 4) {
      Text("Vote in · \(min(done, total)) of \(total)")
        .font(Map.label(14))
        .foregroundStyle(Map.ink)
      HStack(spacing: 6) {
      ForEach(0..<total, id: \.self) { index in
        Image(systemName: index < done ? "checkmark.circle.fill" : "circle.dashed")
          .font(.system(size: 22, weight: .bold))
          .foregroundStyle(index < done ? Color(hex: 0x3F8F4F) : Map.faded)
          .contentTransition(.symbolEffect(.replace))
      }
      }
    }
    .frame(minHeight: 58)
    .padding(.horizontal, 22)
    .padding(.vertical, 6)
    .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Map.paper))
    .animation(.spring, value: done)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("\(done) of \(total) votes in")
  }
}

/// What the computer players have said in a practice round.
struct ClueFeed: View {
  let clues: [PracticeClue]
  var height: CGFloat = 96

  var body: some View {
    ScrollViewReader { proxy in
      ScrollView {
        VStack(alignment: .leading, spacing: 6) {
          if clues.isEmpty {
            Text("Listen for clues from the other players…").foregroundStyle(Map.faded)
          }
          ForEach(clues) { clue in
            (Text(clue.name + ": ").fontWeight(.black) + Text(clue.text))
              .foregroundStyle(Map.ink)
              .fixedSize(horizontal: false, vertical: true)
              .id(clue.id)
          }
        }
        .font(Map.body(14))
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .frame(maxHeight: height)
      .onChange(of: clues.count) { _, _ in
        if let last = clues.last { withAnimation { proxy.scrollTo(last.id, anchor: .bottom) } }
      }
    }
    .paperCard(12)
  }
}
