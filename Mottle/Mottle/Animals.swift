import SwiftUI

struct Walker: Identifiable, Equatable {
    var id: UUID
    var penID: Int
    var color: Character
    var cell: Int
    var departed: Date
    var pickedUp: Bool

    static let outbound: TimeInterval = 0.32
    static let hold: TimeInterval = 0.06
    static let inbound: TimeInterval = 0.32
    static var trip: TimeInterval { outbound + hold + inbound }

    func progress(at now: Date) -> CGFloat {
        let elapsed = now.timeIntervalSince(departed)
        if elapsed <= Self.outbound {
            return CGFloat(max(0, elapsed / Self.outbound))
        }
        if elapsed <= Self.outbound + Self.hold {
            return 1
        }
        let back = (elapsed - Self.outbound - Self.hold) / Self.inbound
        return CGFloat(max(0, 1 - back))
    }

    func carrying(at now: Date) -> Bool {
        now.timeIntervalSince(departed) >= Self.outbound
    }

    func finished(at now: Date) -> Bool {
        pickedUp && now.timeIntervalSince(departed) >= Self.trip
    }
}

struct YardFrames: PreferenceKey {
    static var defaultValue: [String: CGRect] = [:]

    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct AnimalFigure: View {
    var color: Color
    var eye: Color = Theme.night
    var carrying: Color?
    var facing: CGSize
    var bob: CGFloat

    var body: some View {
        let length = hypot(facing.width, facing.height)
        let dx = length > 0.1 ? facing.width / length : 0
        let dy = length > 0.1 ? facing.height / length : -1
        ZStack {
            ForEach(0..<4, id: \.self) { leg in
                Capsule()
                    .fill(color)
                    .overlay(Capsule().stroke(Theme.night, lineWidth: 0.8))
                    .frame(width: 3.2, height: 7)
                    .offset(
                        x: CGFloat(leg < 2 ? -6 : 6),
                        y: CGFloat(leg.isMultiple(of: 2) ? -4 : 6) + bob
                    )
            }
            Ellipse()
                .fill(color)
                .overlay(Ellipse().stroke(Theme.night, lineWidth: 1.2))
                .frame(width: 18, height: 14)
            Circle()
                .fill(color)
                .overlay(Circle().stroke(Theme.night, lineWidth: 1.1))
                .frame(width: 11, height: 11)
                .offset(x: dx * 10, y: dy * 10)
            Circle()
                .fill(eye)
                .frame(width: 2.2, height: 2.2)
                .offset(x: dx * 11 - dy * 2.2, y: dy * 11 + dx * 2.2)
            Circle()
                .fill(eye)
                .frame(width: 2.2, height: 2.2)
                .offset(x: dx * 11 + dy * 2.2, y: dy * 11 - dx * 2.2)
            if let carrying {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(carrying)
                    .overlay(
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .stroke(Theme.ink.opacity(0.4), lineWidth: 1)
                    )
                    .frame(width: 11, height: 11)
                    .offset(x: -dx * 3, y: -dy * 3 - 12)
            }
        }
        .frame(width: 32, height: 32)
        .accessibilityHidden(true)
    }
}

struct PenHerd: View {
    var color: Character
    var count: Int
    var compact: Bool
    var figure: Color? = nil

    var body: some View {
        let paint = figure ?? Theme.paint(color)
        let eye = figure == nil ? Theme.night : Theme.paint(color)
        HStack(spacing: compact ? 1 : 2) {
            ForEach(0..<min(2, max(count, 0)), id: \.self) { index in
                AnimalFigure(
                    color: paint,
                    eye: eye,
                    carrying: nil,
                    facing: CGSize(width: 0, height: -1),
                    bob: index.isMultiple(of: 2) ? 0 : 0.6
                )
                .scaleEffect(compact ? 0.62 : 0.7)
            }
        }
        .frame(height: compact ? 20 : 24)
        .opacity(count > 0 ? 1 : 0.25)
    }
}
