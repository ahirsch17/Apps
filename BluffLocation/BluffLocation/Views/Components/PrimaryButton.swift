import SwiftUI

extension Color {
  init(hex: UInt32) {
    self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
  }
}

/// Road-map colors, taken from the app icon.
enum Map {
  static let ink = Color(hex: 0x1D2B3A)
  static let faded = Color(hex: 0x55626D)
  static let paper = Color(hex: 0xFBF6E9)
  static let land = Color(hex: 0xEFE7D2)
  static let park = Color(hex: 0xCBE0AE)
  static let water = Color(hex: 0x9FD4E4)
  static let road = Color(hex: 0xFFD36B)
  static let pin = Color(hex: 0xD93A2B)
  static let pinDark = Color(hex: 0x96221A)
  static let sun = Color(hex: 0xFFC629)

  static func title(_ size: CGFloat) -> Font { .system(size: grown(size, most: 1.25), weight: .black, design: .rounded) }
  static func label(_ size: CGFloat) -> Font { .system(size: grown(size, most: 1.6), weight: .bold, design: .rounded) }

  /// Follows the reader's text size, up to what still fits on one game screen.
  private static func grown(_ size: CGFloat, most: CGFloat) -> CGFloat {
    min(UIFontMetrics(forTextStyle: .body).scaledValue(for: size), size * most)
  }

  /// Marker colors handed to players in the order they joined.
  static let markers: [Color] = [0xD93A2B, 0x1F7A8C, 0xE08E1B, 0x4B7F3A, 0x7A4B2E, 0x27517A, 0xB8558A, 0x39434D].map(Color.init(hex:))
}

/// A chunky key that sinks when pressed.
struct KeyStyle: ButtonStyle {
  var face = Map.pin
  var edge = Map.pinDark
  var text = Color.white
  @Environment(\.isEnabled) private var isEnabled

  func makeBody(configuration: Configuration) -> some View {
    let down = configuration.isPressed
    configuration.label
      .font(Map.title(20))
      .foregroundStyle(isEnabled ? text : Map.faded)
      .frame(maxWidth: .infinity, minHeight: 58)
      .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(isEnabled ? face : Color(hex: 0xDCD4BF)))
      .offset(y: down ? 5 : 0)
      .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(isEnabled ? edge : Color(hex: 0xC4BBA3)).offset(y: 5))
      .padding(.bottom, 5)
      .animation(.spring(duration: 0.15), value: down)
      .sensoryFeedback(.impact(weight: .medium), trigger: down) { _, new in new }
  }

  static let paper = KeyStyle(face: .white, edge: Color(hex: 0xC9BE9F), text: Map.ink)
}

/// The street map behind every screen.
struct MapBackground: View {
  var body: some View {
    Canvas { context, size in
      let w = size.width, h = size.height
      context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Map.land))

      for park in [CGRect(x: -0.1, y: 0.06, width: 0.42, height: 0.17), CGRect(x: 0.66, y: 0.36, width: 0.5, height: 0.2), CGRect(x: 0.08, y: 0.72, width: 0.34, height: 0.16)] {
        let rect = CGRect(x: park.minX * w, y: park.minY * h, width: park.width * w, height: park.height * h)
        context.fill(Path(roundedRect: rect, cornerRadius: 26), with: .color(Map.park.opacity(0.75)))
      }

      var river = Path()
      river.move(to: CGPoint(x: w * 1.1, y: h * 0.1))
      river.addCurve(to: CGPoint(x: -w * 0.1, y: h * 0.62), control1: CGPoint(x: w * 0.4, y: h * 0.2), control2: CGPoint(x: w * 0.72, y: h * 0.55))
      context.stroke(river, with: .color(Map.water.opacity(0.8)), style: StrokeStyle(lineWidth: 46, lineCap: .round))

      func street(_ a: (CGFloat, CGFloat), _ b: (CGFloat, CGFloat), _ width: CGFloat, _ color: Color) {
        var path = Path()
        path.move(to: CGPoint(x: a.0 * w, y: a.1 * h))
        path.addLine(to: CGPoint(x: b.0 * w, y: b.1 * h))
        context.stroke(path, with: .color(color), lineWidth: width)
      }
      for i in 0..<8 {
        let y = CGFloat(i) * 0.15 - 0.05
        street((-0.1, y + 0.07), (1.1, y - 0.03), 7, .white.opacity(0.85))
      }
      for i in 0..<5 {
        let x = CGFloat(i) * 0.27 - 0.08
        street((x, -0.05), (x + 0.13, 1.05), 7, .white.opacity(0.85))
      }
      street((-0.1, 0.33), (1.1, 0.24), 13, Map.road.opacity(0.9))
      street((0.62, -0.05), (0.42, 1.05), 13, Map.road.opacity(0.9))
    }
    .ignoresSafeArea()
    .accessibilityHidden(true)
  }
}

/// A map pin holding a player's initial.
struct Marker: View {
  let name: String
  let index: Int
  var size: CGFloat = 54

  var body: some View {
    let color = Map.markers[index % Map.markers.count]
    ZStack(alignment: .top) {
      PinShape().fill(color)
      Circle().fill(.white).padding(size * 0.14).frame(width: size, height: size)
      Text(name.prefix(1).uppercased())
        .font(Map.title(size * 0.42))
        .foregroundStyle(color)
        .frame(width: size, height: size)
    }
    .frame(width: size, height: size * 1.28)
    .accessibilityHidden(true)
  }
}

struct PinShape: Shape {
  func path(in rect: CGRect) -> Path {
    let r = rect.width / 2
    let center = CGPoint(x: rect.midX, y: rect.minY + r)
    var path = Path()
    path.addArc(center: center, radius: r, startAngle: .degrees(150), endAngle: .degrees(30), clockwise: false)
    path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.midX + r * 0.45, y: rect.maxY - r * 0.4))
    path.addQuadCurve(to: CGPoint(x: center.x - r * cos(.pi / 6), y: center.y + r * 0.5), control: CGPoint(x: rect.midX - r * 0.45, y: rect.maxY - r * 0.4))
    path.closeSubpath()
    return path
  }
}

extension View {
  func paperCard(_ padding: CGFloat = 18) -> some View {
    self.padding(padding)
      .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Map.paper).shadow(color: Map.ink.opacity(0.18), radius: 0, y: 4))
  }
}
