import SwiftUI

/// The whole game in four pictures.
struct RulesView: View {
  @Environment(\.dismiss) private var dismiss

  @Environment(\.dynamicTypeSize) private var typeSize

  private let steps: [(symbol: String, color: UInt32, title: String, line: String)] = [
    ("person.3.fill", 0x4B7F3A, "Gather 3 to 8 players", "Everyone needs Hideout on their own iPhone. One person hosts and the rest join nearby with the code."),
    ("mappin.and.ellipse", 0x1E9BB3, "Everyone gets a place", "Except the spy, who has to work it out. Tap your card to peek."),
    ("bubble.left.and.bubble.right.fill", 0xE08E1B, "Ask each other questions", "Take turns asking out loud. Show you know the place without giving it away."),
    ("hand.point.right.fill", 0xD93A2B, "Accuse the spy", "Open your card and vote. Most votes wins. A tie or a wrong pick and the spy escapes."),
    ("scope", 0x1D2B3A, "Spy: guess the place", "Every place is on one screen, so you don't have to scroll. One guess, or stay hidden until time runs out."),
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
