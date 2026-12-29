import SwiftUI

struct LobbyView: View {
  @EnvironmentObject private var store: HideoutStore
  @Environment(\.dynamicTypeSize) private var typeSize
  let room: Room
  @State private var removing: String?
  @State private var confirmLeave = false
  @State private var showPlaces = false

  var body: some View {
    FittingScreen {
      HStack {
        LeaveButton {
          if room.isHost, room.players.count > 1, !store.isPractice { confirmLeave = true } else { store.leave() }
        }
        Button { showPlaces = true } label: {
          Image(systemName: "map.fill")
            .font(.system(size: 16, weight: .black))
            .foregroundStyle(Map.ink)
            .frame(width: 44, height: 44)
            .background(Circle().fill(Map.paper).shadow(color: Map.ink.opacity(0.2), radius: 0, y: 3))
        }
        .accessibilityLabel("See all places")
        .accessibilityHint("Learn the places before the first round.")
        Spacer()
        Text("\(room.players.count) of \(Room.maximumPlayers) players")
          .font(Map.label(14))
          .foregroundStyle(Map.ink)
          .padding(.horizontal, 12)
          .padding(.vertical, 6)
          .background(Capsule().fill(Map.paper))
      }

      if store.isPractice {
        VStack(spacing: 8) {
          Label("Practice game", systemImage: "person.fill.questionmark")
            .font(Map.title(24))
            .foregroundStyle(Map.ink)
          Text("Play three computer players. Take turns asking and answering questions on screen. Find the spy, or blend in when you're the spy.")
            .font(Map.label(15))
            .foregroundStyle(Map.faded)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .paperCard()
      } else {
        codeCard
      }

      LazyVGrid(columns: Array(repeating: GridItem(.flexible(), alignment: .top), count: typeSize.isAccessibilitySize ? 2 : 4), spacing: 18) {
        ForEach(Array(room.players.enumerated()), id: \.element) { index, name in
          seat(name, index: index)
            .transition(.offset(y: -60).combined(with: .opacity))
        }
        if room.players.count < Room.maximumPlayers, !store.isPractice {
          ForEach(0..<max(1, Room.minimumPlayers - room.players.count), id: \.self) { _ in
            PinShape()
              .stroke(Map.ink.opacity(0.35), style: StrokeStyle(lineWidth: 2.5, dash: [5, 5]))
              .frame(width: 48, height: 61)
              .accessibilityHidden(true)
          }
        }
      }
      .animation(.spring(duration: 0.45, bounce: 0.45), value: room.players)
      .sensoryFeedback(.success, trigger: room.players.count) { old, new in new > old }

      if room.isHost, room.players.count > 1, !store.isPractice {
        Text("Tap a player to remove them.")
          .font(Map.label(13))
          .foregroundStyle(Map.faded)
          .padding(.horizontal, 10)
          .padding(.vertical, 4)
          .background(Capsule().fill(Map.paper.opacity(0.85)))
      }

      MatchControls(room: room)

      Spacer(minLength: 0)
    } footer: {
      if let message = store.message {
        Notice(text: message, settings: store.suggestsSettings)
      }

      if room.isHost {
        RoundLengthControl(minutes: room.minutes, editable: true)

        Button(startTitle) { store.start() }
          .buttonStyle(KeyStyle())
          .disabled(!room.canStart)
      } else {
        Text("Waiting for \(room.host ?? "the host") to start · \(room.minutes) min rounds")
          .font(Map.label(17))
          .foregroundStyle(Map.ink)
          .multilineTextAlignment(.center)
          .frame(maxWidth: .infinity)
          .paperCard(14)
      }
    }
    .sheet(isPresented: $showPlaces) { PlacesView() }
    .removePlayerDialog($removing)
    .confirmationDialog("End this game for everyone?", isPresented: $confirmLeave, titleVisibility: .visible) {
      Button("End game", role: .destructive) { store.leave() }
    }
  }

  private var codeCard: some View {
    VStack(spacing: 8) {
      HStack {
        Text("Game code")
          .font(Map.label(15))
          .foregroundStyle(Map.faded)
          .accessibilityHidden(true)
        Spacer()
        ShareLink(item: "Join my Hideout game. The code is \(room.code.uppercased()).") {
          Label("Share", systemImage: "square.and.arrow.up")
            .font(Map.label(15))
            .foregroundStyle(Map.pinDark)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Share code")
      }
      .padding(.vertical, -8)
      HStack(spacing: 6) {
        ForEach(Array(room.code.uppercased().enumerated()), id: \.offset) { _, letter in
          Text(String(letter))
            .font(.system(size: 30, weight: .heavy, design: .monospaced))
            .minimumScaleFactor(0.6)
            .foregroundStyle(Map.ink)
            .frame(maxWidth: 46, minHeight: 56)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Map.sun))
        }
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel("Game code \(room.code.uppercased().map(String.init).joined(separator: " "))")

      Text(room.isHost
           ? "Friends nearby join with this code. Locking the phone is fine. Closing Hideout ends the game."
           : "Others nearby can join with this code.")
        .font(Map.label(14))
        .foregroundStyle(Map.ink)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    }
    .frame(maxWidth: .infinity)
    .paperCard(16)
  }

  @ViewBuilder private func seat(_ name: String, index: Int) -> some View {
    let content = VStack(spacing: 4) {
      Marker(name: name, index: index, size: 48)
      PlayerName(name)
      if name == room.host {
        Text("Host").font(Map.label(12)).foregroundStyle(Map.faded)
      }
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(name == room.host ? "\(name), host" : name)

    if room.isHost, name != room.me, !store.isPractice {
      Button { removing = name } label: { content }
        .buttonStyle(.plain)
        .accessibilityHint("Remove this player")
    } else {
      content
    }
  }

  private var startTitle: String {
    let missing = Room.minimumPlayers - room.players.count
    return missing > 0 ? "\(missing) more to start" : "Start"
  }

}

/// How long the whole game runs and whether cards carry roles.
struct MatchControls: View {
  @EnvironmentObject private var store: HideoutStore
  let room: Room

  var body: some View {
    VStack(spacing: 8) {
      if room.isHost {
        Stepper(value: Binding(get: { room.settings.rounds }, set: { store.setRounds($0) }), in: MatchSettings.roundRange) {
          Text(room.settings.rounds == 1 ? "1 round" : "\(room.settings.rounds) rounds")
        }
        .accessibilityIdentifier("rounds")
        Toggle("Give everyone a role", isOn: Binding(get: { room.settings.roles }, set: { store.setRoles($0) }))
          .tint(Map.pin)
      } else {
        Text("\(room.settings.rounds) round\(room.settings.rounds == 1 ? "" : "s") · \(room.settings.roles ? "roles on" : "roles off")")
          .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
    .font(Map.label(15))
    .foregroundStyle(Map.ink)
    .paperCard(12)
  }
}

/// Default is 8 minutes. The host can change it from 3 to 15 before a round.
struct RoundLengthControl: View {
  @EnvironmentObject private var store: HideoutStore
  let minutes: Int
  var editable: Bool

  var body: some View {
    HStack(spacing: 18) {
      if editable {
        roundButton("minus", label: "Less time") { store.setMinutes(minutes - 1) }
          .disabled(minutes <= Room.minuteRange.lowerBound)
      }
      VStack(spacing: 0) {
        Text("Round length").font(Map.label(12)).foregroundStyle(Map.faded)
        Text("\(minutes) min")
          .font(Map.title(24))
          .foregroundStyle(Map.ink)
          .contentTransition(.numericText())
      }
      .frame(minWidth: 96)
      .accessibilityElement(children: .ignore)
      .accessibilityLabel("Round length \(minutes) minutes")
      if editable {
        roundButton("plus", label: "More time") { store.setMinutes(minutes + 1) }
          .disabled(minutes >= Room.minuteRange.upperBound)
      }
    }
    .padding(.horizontal, 8)
    .padding(.vertical, 6)
    .background(Capsule().fill(Map.paper.opacity(0.9)))
    .animation(.snappy, value: minutes)
  }

  private func roundButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Image(systemName: symbol)
        .font(.system(size: 18, weight: .black))
        .foregroundStyle(Map.ink)
        .frame(width: 48, height: 48)
        .background(Circle().fill(.white).shadow(color: Map.ink.opacity(0.2), radius: 0, y: 3))
    }
    .accessibilityLabel(label)
  }
}

extension View {
  func removePlayerDialog(_ player: Binding<String?>) -> some View {
    modifier(RemovePlayerDialog(player: player))
  }
}

private struct RemovePlayerDialog: ViewModifier {
  @EnvironmentObject private var store: HideoutStore
  @Binding var player: String?

  func body(content: Content) -> some View {
    content.confirmationDialog(
      "Remove \(player ?? "this player")?",
      isPresented: Binding(get: { player != nil }, set: { if !$0 { player = nil } }),
      titleVisibility: .visible,
      presenting: player
    ) { name in
      Button("Remove \(name)", role: .destructive) { store.remove(name) }
    } message: { _ in
      Text("They won't be able to rejoin this game.")
    }
  }
}

struct PlayerName: View {
  let name: String
  init(_ name: String) { self.name = name }
  var body: some View {
    Text(name)
      .font(Map.label(14))
      .foregroundStyle(Map.ink)
      .lineLimit(1)
      .minimumScaleFactor(0.6)
      .padding(.horizontal, 8)
      .padding(.vertical, 3)
      .background(Capsule().fill(Map.paper))
  }
}

struct LeaveButton: View {
  let action: () -> Void
  var body: some View {
    Button(action: action) {
      Image(systemName: "xmark")
        .font(.system(size: 16, weight: .black))
        .foregroundStyle(Map.ink)
        .frame(width: 44, height: 44)
        .background(Circle().fill(Map.paper).shadow(color: Map.ink.opacity(0.2), radius: 0, y: 3))
    }
    .accessibilityLabel("Leave game")
  }
}
