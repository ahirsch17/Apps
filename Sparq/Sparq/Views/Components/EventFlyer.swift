import SwiftUI

/// The flyer for an event: one flat poster color, one oversized symbol running off the corner.
/// Color says what kind of event it is, so a list can be scanned without reading.
struct EventFlyer: View {
    let event: CampusEventCard
    /// The symbol's size next to the flyer's shorter side.
    var symbolScale: CGFloat = 0.62
    /// Pushes the symbol toward the bottom-right corner on large flyers. Small tiles keep it centered.
    var bleeds = false

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let paper = event.flyerColor
            ZStack {
                paper.fill
                Circle()
                    .fill(paper.shape)
                    .frame(width: side * 1.25, height: side * 1.25)
                    .position(x: bleeds ? geo.size.width * 0.86 : side * 0.72, y: bleeds ? geo.size.height * 0.34 : side * 0.78)
                Image(systemName: event.flyerSymbol)
                    .resizable()
                    .scaledToFit()
                    .frame(width: side * symbolScale, height: side * symbolScale)
                    .foregroundStyle(paper.ink)
                    .rotationEffect(.degrees(bleeds ? -10 : 0))
                    .position(x: bleeds ? geo.size.width - side * 0.36 : geo.size.width / 2,
                              y: bleeds ? side * 0.32 : geo.size.height / 2)
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

struct FlyerColor {
    let fill: Color
    let shape: Color
    let ink: Color

    static let marigold = FlyerColor(fill: SparqTheme.fill, shape: Color(red: 1.0, green: 0.85, blue: 0.48), ink: SparqTheme.ink)
    static let maroon = FlyerColor(fill: SparqTheme.vtMaroon, shape: Color(red: 0.64, green: 0.19, blue: 0.34), ink: Color(red: 1.0, green: 0.90, blue: 0.80))
    static let green = FlyerColor(fill: Color(red: 0.05, green: 0.42, blue: 0.30), shape: Color(red: 0.10, green: 0.53, blue: 0.38), ink: Color(red: 0.98, green: 0.93, blue: 0.70))
    static let navy = FlyerColor(fill: SparqTheme.ink, shape: Color(red: 0.14, green: 0.23, blue: 0.41), ink: SparqTheme.fill)
    static let orange = FlyerColor(fill: Color(red: 0.84, green: 0.31, blue: 0.13), shape: Color(red: 0.93, green: 0.43, blue: 0.22), ink: Color(red: 1.0, green: 0.94, blue: 0.84))
    static let sky = FlyerColor(fill: Color(red: 0.60, green: 0.81, blue: 0.88), shape: Color(red: 0.75, green: 0.89, blue: 0.93), ink: SparqTheme.ink)
}

extension CampusEventCard {
    /// The sport or thing itself when the title names it, or the interest's own symbol.
    var flyerSymbol: String {
        let name = title.lowercased()
        let known = [("flag football", "flag.fill"), ("football", "football.fill"), ("basketball", "basketball.fill"), ("volleyball", "volleyball.fill"),
                     ("softball", "baseball.fill"), ("baseball", "baseball.fill"), ("soccer", "soccerball"), ("career", "briefcase.fill"),
                     ("board game", "dice.fill"), ("game night", "dice.fill"), ("yoga", "figure.yoga"), ("run", "figure.run"), ("volunteer", "hands.sparkles.fill")]
        return known.first { name.contains($0.0) }?.1 ?? interestIcon
    }

    var flyerColor: FlyerColor {
        switch category {
        case "official": return .maroon
        case "im": return .navy
        case "pickup": return .green
        case "clubs": return .orange
        case "popups", "local": return .sky
        default: return .marigold
        }
    }
}

/// The next event, as big as a real flyer.
struct FeaturedFlyer: View {
    let event: CampusEventCard
    let onOpen: () -> Void
    /// Keeps bigger text below the symbol.
    @ScaledMetric private var symbolRoom = 96

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 6) {
                Spacer(minLength: symbolRoom)
                Text([event.dayLabel, event.startLabel].compactMap { $0 }.joined(separator: " · "))
                    .font(.headline)
                Text(event.title)
                    .font(SparqFont.poster(40))
                    .lineSpacing(-4)
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(event.location)
                    .font(.body.weight(.medium))
            }
            .foregroundStyle(event.flyerColor.ink)
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 250, alignment: .bottomLeading)
            .background { EventFlyer(event: event, symbolScale: 0.42, bleeds: true) }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
