import SwiftUI

struct LobbyView: View {
  @EnvironmentObject private var store: BluffLocationStore
  let room: Room

  var body: some View {
    VStack(spacing: 18) {
      HStack {
        LeaveButton { store.leave() }
        Spacer()
      }

      VStack(spacing: 12) {
        HStack(spacing: 6) {
          ForEach(Array(room.code.uppercased().enumerated()), id: \.offset) { _, letter in
            Text(String(letter))
              .font(.system(size: 30, weight: .heavy, design: .monospaced))
              .foregroundStyle(Map.ink)
              .frame(maxWidth: 46, minHeight: 56)
              .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Map.sun))
          }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Game code \(room.code.uppercased().map(String.init).joined(separator: " "))")

        ShareLink(item: "Join my BluffLocation game. The code is \(room.code.uppercased()).") {
          Label("Invite", systemImage: "square.and.arrow.up")
        }
        .buttonStyle(KeyStyle.paper)
      }
      .paperCard()

      ScrollView {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 18) {
          ForEach(Array(room.players.enumerated()), id: \.element) { index, name in
            VStack(spacing: 4) {
              Marker(name: name, index: index)
              PlayerName(name)
            }
            .transition(.offset(y: -60).combined(with: .opacity))
          }
          if room.players.count < 8 {
            ForEach(0..<max(1, Room.minimumPlayers - room.players.count), id: \.self) { _ in
              PinShape()
                .stroke(Map.ink.opacity(0.35), style: StrokeStyle(lineWidth: 2.5, dash: [5, 5]))
                .frame(width: 54, height: 69)
                .padding(.bottom, 30)
                .accessibilityHidden(true)
            }
          }
        }
        .padding(.top, 14)
        .animation(.spring(duration: 0.45, bounce: 0.45), value: room.players)
      }
      .scrollBounceBehavior(.basedOnSize)
      .sensoryFeedback(.success, trigger: room.players.count) { old, new in new > old }

      if let message = store.message {
        Text(message).font(Map.label(15)).foregroundStyle(Map.pinDark)
      }

      if room.isHost {
        HStack(spacing: 18) {
          roundButton("minus", label: "Less time") { store.setMinutes(max(3, room.minutes - 1)) }
          Text("\(room.minutes) min")
            .font(Map.title(24))
            .foregroundStyle(Map.ink)
            .contentTransition(.numericText())
            .frame(minWidth: 96)
          roundButton("plus", label: "More time") { store.setMinutes(min(15, room.minutes + 1)) }
        }
        .animation(.snappy, value: room.minutes)

        Button(startTitle) { store.start() }
          .buttonStyle(KeyStyle())
          .disabled(!room.canStart)
      } else {
        Text("\(room.host ?? "The host") starts the game")
          .font(Map.label(18))
          .foregroundStyle(Map.ink)
          .padding(.vertical, 14)
          .padding(.horizontal, 22)
          .background(Capsule().fill(Map.paper))
      }
    }
    .padding(20)
    .frame(maxWidth: 520)
  }

  private var startTitle: String {
    let missing = Room.minimumPlayers - room.players.count
    return missing > 0 ? "\(missing) more to start" : "Start"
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

struct PlayerName: View {
  let name: String
  init(_ name: String) { self.name = name }
  var body: some View {
    Text(name)
      .font(Map.label(14))
      .foregroundStyle(Map.ink)
      .lineLimit(1)
      .minimumScaleFactor(0.7)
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
