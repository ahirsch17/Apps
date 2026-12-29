import SwiftUI

struct PostcardView: View {
  let name: String
  var role: String?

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
            let icon = min(78, geo.size.height * (role == nil ? 0.4 : 0.32))
            VStack(spacing: role == nil ? 6 : 3) {
              Image(systemName: place.symbol).font(.system(size: icon, weight: .bold)).frame(height: icon * 1.2)
              Text(name)
                .font(Map.title(min(30, geo.size.height * 0.2)))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, 14)
              if let role {
                Text(role)
                  .font(Map.label(min(18, geo.size.height * 0.13)))
                  .lineLimit(1)
                  .minimumScaleFactor(0.5)
                  .foregroundStyle(color)
                  .padding(.horizontal, 10)
                  .padding(.vertical, 3)
                  .background(Capsule().fill(.white))
                  .padding(.horizontal, 14)
              }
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
