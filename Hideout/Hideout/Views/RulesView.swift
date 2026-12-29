import SwiftUI

/// The whole game in a few pictures.
struct RulesView: View {
  @Environment(\.dismiss) private var dismiss

  @Environment(\.dynamicTypeSize) private var typeSize

  private let steps: [(symbol: String, color: UInt32, title: String, line: String)] = [
    ("person.3.fill", 0x4B7F3A, "Gather 3 to 8 players", "Everyone needs Hideout on their own iPhone. One person hosts and the rest join nearby with the code."),
    ("mappin.and.ellipse", 0x1E9BB3, "Peek at your card", "Everyone shares one secret place and gets their own role there, except the spy. Play your role if your group likes."),
    ("bubble.left.and.bubble.right.fill", 0xE08E1B, "Take turns asking", "On your turn, pick someone and ask one question out loud. They answer and then ask someone else, but never straight back. Hint that you know the place without naming it."),
    ("hand.point.right.fill", 0xD93A2B, "Accuse once a round", "Anyone, even the spy, can stop the clock and name a suspect. Everyone except that suspect must vote yes. One no and the clock starts again."),
    ("clock.fill", 0x7B5B33, "When time runs out", "Each player takes a turn naming a suspect, going around the table. Again everyone else must agree. If nobody is agreed on, the spy wins."),
    ("scope", 0x1D2B3A, "Spy: guess the place", "While the clock is running, the spy can step forward and guess the place once. A right guess wins; a wrong one loses."),
    ("star.fill", 0x27517A, "Keep score", "When the table wins, each player gets 1 point, or 2 for the one who accused the spy. A winning spy gets 4 for a right guess or a wrong accusation, and 2 for lasting until nobody is agreed on. The highest total after the last round wins."),
  ]

  var body: some View {
    ScrollView {
      VStack(spacing: 14) {
        Text("How to play").font(Map.title(32)).foregroundStyle(Map.ink).padding(.vertical, 10)
        ForEach(steps, id: \.title) { step in
          let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 16))
          layout {
            Image(systemName: step.symbol)
              .font(.system(size: 28, weight: .bold))
              .foregroundStyle(.white)
              .frame(width: 68, height: 68)
              .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color(hex: step.color)))
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
              Text(step.title).font(Map.title(19)).foregroundStyle(Map.ink)
              Text(step.line).font(Map.label(15)).foregroundStyle(Map.faded)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          .paperCard(14)
          .accessibilityElement(children: .combine)
        }
        PlaceList().padding(.top, 10)
        Button("Got it") { dismiss() }.buttonStyle(KeyStyle()).padding(.top, 10)
      }
      .padding(20)
      .frame(maxWidth: 520)
      .frame(maxWidth: .infinity)
    }
    .background(MapBackground())
    .presentationDragIndicator(.visible)
  }
}

/// Every place in the game, to study before the first round.
struct PlacesView: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    ScrollView {
      VStack(spacing: 16) {
        PlaceList()
        Button("Done") { dismiss() }.buttonStyle(KeyStyle())
      }
      .padding(20)
      .padding(.top, 10)
      .frame(maxWidth: 520)
      .frame(maxWidth: .infinity)
    }
    .background(MapBackground())
    .presentationDragIndicator(.visible)
  }
}

private struct PlaceList: View {
  @Environment(\.dynamicTypeSize) private var typeSize

  var body: some View {
    VStack(spacing: 10) {
      Text("The \(Place.all.count) places").font(Map.title(24)).foregroundStyle(Map.ink)
      Text("Get to know them before you start. Looking during a round can give the spy away.")
        .font(Map.label(14)).foregroundStyle(Map.faded)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
      LazyVGrid(columns: [GridItem(.adaptive(minimum: typeSize.isAccessibilitySize ? 140 : 78), spacing: 8)], spacing: 8) {
        ForEach(Place.all.sorted { $0.name < $1.name }, id: \.name) { place in
          VStack(spacing: 4) {
            Image(systemName: place.symbol)
              .font(.system(size: 18, weight: .bold))
              .foregroundStyle(Color(hex: place.color))
              .frame(height: 22)
              .accessibilityHidden(true)
            Text(place.name)
              .font(Map.label(12))
              .foregroundStyle(Map.ink)
              .multilineTextAlignment(.center)
              .lineLimit(2)
              .minimumScaleFactor(0.7)
          }
          .padding(6)
          .frame(maxWidth: .infinity, minHeight: 70)
          .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(hex: place.color).opacity(0.14)))
        }
      }
    }
    .frame(maxWidth: .infinity)
    .paperCard(12)
  }
}
