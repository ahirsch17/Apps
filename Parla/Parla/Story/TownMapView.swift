import SwiftUI

/// Stylized town map with pins — each language’s geography, not a cloned plaza list.
struct TownMapView: View {
    let language: Language
    var currentTopicID: String?
    var passedKinds: Set<String> = []
    var compact = false
    /// True on dark photo cards. On the light Journey card the title and caption need ink, not white.
    var onDark = true
    var onSelect: ((GeoPin) -> Void)?

    private var pins: [GeoPin] { TownGeography.pins(for: language) }
    private var active: GeoPin? {
        guard let id = currentTopicID else { return nil }
        return TownGeography.pin(for: language, topicID: id)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(TownGeography.mapTitle(for: language))
                    .font(Parla.display(compact ? 18 : 22))
                    .foregroundStyle(onDark ? .white : Parla.ink)
                Spacer(minLength: 0)
                if let active {
                    Text(active.title)
                        .font(Parla.caption(13))
                        .foregroundStyle(onDark ? .white.opacity(0.85) : Parla.muted)
                        .lineLimit(1)
                }
            }

            GeometryReader { geo in
                ZStack {
                    mapBackdrop
                    ForEach(pins) { pin in
                        pinButton(pin, in: geo.size)
                    }
                }
            }
            .frame(height: compact ? 160 : 220)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
            )

            if let active, !compact {
                VStack(alignment: .leading, spacing: 4) {
                    Text(active.blurb)
                        .font(Parla.uiBold(14))
                        .foregroundStyle(onDark ? .white : Parla.ink)
                    Text(active.history)
                        .font(Parla.ui(13))
                        .foregroundStyle(onDark ? .white.opacity(0.8) : Parla.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var mapBackdrop: some View {
        ZStack {
            LinearGradient(
                colors: language.mapColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            // Soft land / water shapes — not a real GIS map, but not a blank card either.
            Ellipse()
                .fill(Color.white.opacity(0.08))
                .frame(width: 220, height: 120)
                .rotationEffect(.degrees(-18))
                .offset(x: -40, y: 20)
            Ellipse()
                .fill(Color.black.opacity(0.12))
                .frame(width: 160, height: 90)
                .offset(x: 70, y: -30)
            // Coast / forest edge line
            Path { path in
                path.move(to: CGPoint(x: 0, y: 140))
                path.addCurve(to: CGPoint(x: 320, y: 160), control1: CGPoint(x: 80, y: 100), control2: CGPoint(x: 200, y: 190))
            }
            .stroke(Color.white.opacity(0.22), lineWidth: 2)
        }
    }

    private func pinButton(_ pin: GeoPin, in size: CGSize) -> some View {
        let here = active?.id == pin.id
        let done = pin.kinds.contains { passedKinds.contains($0) }
        return Button {
            onSelect?(pin)
        } label: {
            VStack(spacing: 2) {
                ZStack {
                    Circle()
                        .fill(here ? Parla.turn : (done ? Parla.success : Color.white.opacity(0.9)))
                        .frame(width: here ? 18 : 14, height: here ? 18 : 14)
                    Circle()
                        .stroke(Color.black.opacity(0.25), lineWidth: 1)
                        .frame(width: here ? 18 : 14, height: here ? 18 : 14)
                }
                if here || !compact {
                    Text(pin.title.split(separator: "·").first.map(String.init)?.trimmingCharacters(in: .whitespaces) ?? pin.title)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.55), radius: 1, y: 1)
                        .lineLimit(1)
                        .frame(maxWidth: 88)
                }
            }
        }
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(Rectangle())
        .buttonStyle(.plain)
        .position(x: pin.x * size.width, y: pin.y * size.height)
        .accessibilityLabel(pin.title)
    }
}

private extension Language {
    var mapColors: [Color] {
        switch self {
        case .spanish:
            return [Color(red: 0.20, green: 0.45, blue: 0.55), Color(red: 0.55, green: 0.42, blue: 0.28), Color(red: 0.15, green: 0.35, blue: 0.48)]
        case .german:
            return [Color(red: 0.22, green: 0.38, blue: 0.32), Color(red: 0.40, green: 0.34, blue: 0.28), Color(red: 0.18, green: 0.30, blue: 0.28)]
        case .portuguese:
            return [Color(red: 0.15, green: 0.42, blue: 0.48), Color(red: 0.55, green: 0.40, blue: 0.22), Color(red: 0.12, green: 0.32, blue: 0.40)]
        case .italian:
            return [Color(red: 0.28, green: 0.42, blue: 0.30), Color(red: 0.55, green: 0.45, blue: 0.28), Color(red: 0.22, green: 0.35, blue: 0.28)]
        case .tagalog:
            return [Color(red: 0.12, green: 0.40, blue: 0.48), Color(red: 0.25, green: 0.48, blue: 0.38), Color(red: 0.10, green: 0.30, blue: 0.42)]
        case .korean:
            return [Color(red: 0.25, green: 0.35, blue: 0.48), Color(red: 0.45, green: 0.38, blue: 0.35), Color(red: 0.18, green: 0.28, blue: 0.40)]
        case .hindi:
            return [Color(red: 0.55, green: 0.38, blue: 0.25), Color(red: 0.45, green: 0.28, blue: 0.30), Color(red: 0.35, green: 0.32, blue: 0.28)]
        case .mandarin:
            return [Color(red: 0.30, green: 0.42, blue: 0.40), Color(red: 0.40, green: 0.35, blue: 0.28), Color(red: 0.22, green: 0.35, blue: 0.38)]
        case .russian:
            return [Color(red: 0.28, green: 0.36, blue: 0.45), Color(red: 0.35, green: 0.32, blue: 0.30), Color(red: 0.20, green: 0.28, blue: 0.38)]
        }
    }
}
