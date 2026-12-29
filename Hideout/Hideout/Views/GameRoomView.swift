import SwiftUI

/// The round itself: the clock, a face-down card, and whatever the table is doing.
struct RoundView: View {
  @EnvironmentObject private var store: HideoutStore
  let room: Room

  @State private var cardUp = false
  @State private var pick: String?
  @State private var accusing = false
  @State private var confirmLeave = false
  @State private var confirmReveal = false
  @State private var showRules = false
  @State private var guessed = false
  @Environment(\.dynamicTypeSize) private var typeSize
  @Environment(\.scenePhase) private var phase
  private let clock = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

  var body: some View {
    GeometryReader { geo in
      content(compact: geo.size.height < 700 || typeSize.isAccessibilitySize, height: geo.size.height)
        .frame(width: geo.size.width, height: geo.size.height)
    }
  }

  private var guessing: Bool { room.isSpy && room.spyRevealed }

  @ViewBuilder private func content(compact: Bool, height: CGFloat) -> some View {
    let spyButton = cardUp && room.canGuess && !accusing
    let cardHeight = compact || store.isPractice ? 120 : spyButton ? 160 : min(250, max(160, height * 0.26))
    VStack(spacing: compact ? 8 : 12) {
      ZStack {
        HStack {
          LeaveButton { confirmLeave = true }
          Button { showRules = true } label: {
            Image(systemName: "info.circle.fill")
              .font(.system(size: 22, weight: .bold))
              .foregroundStyle(Map.ink)
              .frame(width: 44, height: 44)
          }
          .accessibilityLabel("How to play")
          Spacer()
          Text("Round \(room.matchRound)/\(room.settings.rounds)")
            .font(Map.label(13))
            .foregroundStyle(Map.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Capsule().fill(Map.paper))
            .accessibilityLabel("Round \(room.matchRound) of \(room.settings.rounds)")
        }
        TimelineView(.periodic(from: .now, by: 1)) { context in
          let left = Int(room.secondsLeft(now: context.date).rounded(.up))
          HStack(spacing: 6) {
            if !room.clockRunning { Image(systemName: "pause.fill").font(.system(size: 16, weight: .black)) }
            Text(String(format: "%d:%02d", left / 60, left % 60))
              .font(Map.title(28).monospacedDigit())
          }
          .foregroundStyle(left <= 30 ? .white : Map.ink)
          .padding(.horizontal, 18)
          .padding(.vertical, 6)
          .background(Capsule().fill(left <= 30 ? Map.pin : Map.sun))
          .accessibilityElement(children: .ignore)
          .accessibilityLabel("\(left / 60) minutes \(left % 60) seconds left" + (room.clockRunning ? "" : ", paused"))
        }
      }

      if let message = store.message { Notice(text: message) }

      if guessing {
        SecretCard(room: room, isUp: .constant(true))
          .frame(height: compact ? 76 : 92)
        placePicker.layoutPriority(1)
        Spacer(minLength: 0)
      } else if room.spyRevealed {
        Spacer(minLength: 0)
        Panel(title: "\(room.spy ?? "Someone") is the spy!",
              line: "\(room.spy ?? "The spy") has stepped forward and is picking a place.")
        Spacer(minLength: 0)
      } else {
        SecretCard(room: room, isUp: $cardUp)
          .frame(height: cardHeight)
        if spyButton {
          Button("Step forward and guess") { confirmReveal = true }
            .buttonStyle(KeyStyle(face: Map.ink, edge: .black))
        }
        Group {
          if let vote = room.accusation {
            VotePanel(room: room, vote: vote)
          } else if room.finale {
            finalPanel
          } else if accusing, room.canAccuse {
            accusePanel
          } else if store.isPractice {
            PracticePanel(room: room)
          } else {
            TurnPanel(room: room)
          }
        }
        .frame(maxHeight: .infinity)
        .layoutPriority(1)

        if room.clockRunning, !accusing {
          Button(room.canAccuse ? "Accuse someone" : "Accusation used") {
            pick = nil
            cardUp = false
            accusing = true
          }
          .buttonStyle(KeyStyle())
          .disabled(!room.canAccuse)
          .accessibilityHint("Stops the clock for a vote. Once per round.")
        }
      }
    }
    .padding(.horizontal, 20)
    .padding(.top, 8)
    .padding(.bottom, 12)
    .frame(maxWidth: 520)
    .onReceive(clock) { _ in store.tick() }
    .onChange(of: phase) { _, now in if now != .active { cardUp = false } }
    .onChange(of: room.accusation?.id) { _, id in
      if id != nil { cardUp = false; accusing = false; pick = nil; confirmReveal = false }
    }
    .onChange(of: room.finale) { _, _ in cardUp = false; accusing = false; pick = nil; confirmReveal = false }
    .onChange(of: room.spyRevealed) { _, _ in pick = nil }
    .onChange(of: store.message) { _, message in if message != nil { guessed = false } }
    .onAppear {
      #if DEBUG
      if Demo.cardUp { cardUp = true }
      if Demo.scene == "spyGuess" { pick = "Zoo" }
      #endif
    }
    .confirmationDialog(endsForAll ? "End this game for everyone?" : "Leave this game?", isPresented: $confirmLeave, titleVisibility: .visible) {
      Button(endsForAll ? "End game" : "Leave", role: .destructive) { store.leave() }
    }
    .sheet(isPresented: $showRules) { RulesView() }
    .confirmationDialog("Show everyone you're the spy?", isPresented: $confirmReveal, titleVisibility: .visible) {
      Button("Reveal and guess", role: .destructive) { store.revealSpy() }
    } message: {
      Text("The clock stops and you get one guess at the place.")
    }
  }

  private var endsForAll: Bool { room.isHost && !store.isPractice }
  /// Five columns keeps every place on one screen, so the spy never has to scroll.
  private var placeColumns: Int { typeSize.isAccessibilitySize ? 2 : 5 }

  // MARK: Accusing

  @ViewBuilder private var finalPanel: some View {
    if room.canAccuse {
      accusePanel
    } else {
      VStack {
        Spacer(minLength: 0)
        Panel(title: "Time's up",
              line: "\(room.finalAccuser ?? "The next player") is choosing who to accuse." + failedLine)
        Spacer(minLength: 0)
      }
    }
  }

  private var failedLine: String {
    guard let failed = room.failed else { return "" }
    return " Not everyone agreed that \(failed.suspect) is the spy."
  }

  private var accusePanel: some View {
    VStack(spacing: 10) {
      Text(room.finale ? "Time's up. Who's the spy?" : "Who's the spy?")
        .font(Map.title(24)).foregroundStyle(Map.ink)
        .multilineTextAlignment(.center)
        .minimumScaleFactor(0.7)
      Text(room.finale
           ? "Everyone except your pick has to agree." + failedLine
           : "The clock stops. Everyone except your pick has to agree. You get one try a round.")
        .font(Map.label(14)).foregroundStyle(Map.ink)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 12).fill(Map.paper.opacity(0.9)))
      ScrollView {
        PlayerGrid(room: room, names: room.suspects, selected: pick) { pick = $0 }
          .padding(4)
      }
      .scrollBounceBehavior(.basedOnSize)
      Button(pick.map { "Accuse \($0)" } ?? "Pick someone") {
        if let pick { store.accuse(pick) }
      }
      .buttonStyle(KeyStyle())
      .lineLimit(1)
      .minimumScaleFactor(0.6)
      .disabled(pick == nil || !room.suspects.contains(pick ?? ""))
      Button(room.finale ? "Pass" : "Not now") {
        if room.finale { store.passFinal() } else { accusing = false }
        pick = nil
      }
      .font(Map.label(16))
      .foregroundStyle(Map.ink)
      .frame(minHeight: 44)
    }
    .sensoryFeedback(.selection, trigger: pick)
  }

  // MARK: Spy

  private var placePicker: some View {
    VStack(spacing: 8) {
      Text("Where are they?").font(Map.title(24)).foregroundStyle(Map.ink)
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
}

/// Face down until tapped, so nobody nearby reads it by accident.
struct SecretCard: View {
  let room: Room
  @Binding var isUp: Bool

  private var label: String {
    guard isUp else { return "Your secret card. Tap to look." }
    if room.isSpy { return "You are the spy" }
    return [room.location, room.role].compactMap { $0 }.joined(separator: ", ")
  }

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
    // Only the card's label is read out, so the hidden face stays hidden.
    .accessibilityRepresentation {
      Button(label) { isUp.toggle() }
    }
  }

  private var back: some View {
    RoundedRectangle(cornerRadius: 26, style: .continuous)
      .fill(Map.ink)
      .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Map.sun, style: StrokeStyle(lineWidth: 2.5, dash: [9, 6])).padding(10))
      .overlay {
        ViewThatFits(in: .vertical) {
          VStack(spacing: 8) {
            Image(systemName: "hand.tap.fill").font(.system(size: 52)).foregroundStyle(Map.sun)
            Text("Tap to peek").font(Map.title(26)).foregroundStyle(.white)
            Text("Keep it to yourself").font(Map.label(15)).foregroundStyle(.white.opacity(0.8))
          }
          .lineLimit(1)
          .minimumScaleFactor(0.6)
          .padding(20)
          HStack(spacing: 14) {
            Image(systemName: "hand.tap.fill").font(.system(size: 34)).foregroundStyle(Map.sun)
            VStack(alignment: .leading, spacing: 2) {
              Text("Tap to peek").font(Map.title(22)).foregroundStyle(.white)
              Text("Keep it to yourself").font(Map.label(15)).foregroundStyle(.white.opacity(0.8))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
          }
          .padding(20)
        }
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
              .font(Map.title(min(28, geo.size.height * 0.24)))
              .foregroundStyle(Map.pinDark)
            Text(room.spyRevealed ? "Everyone knows. Pick the place." : "Blend in and find the place.")
              .font(Map.label(min(15, geo.size.height * 0.14)))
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
      PostcardView(name: room.location ?? "", role: room.role)
    }
  }
}
