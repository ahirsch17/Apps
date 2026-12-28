import SwiftUI
import UIKit

/// The picture someone sends: their island, the week's points, the streak, and which days they moved.
struct StokeShareCardView: View {
    let payload: StokeSharePayload
    /// The player's island. Without it the card is just the numbers.
    var island: UIImage?

    private var goalMet: Bool { payload.percent >= 100 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let island {
                Image(uiImage: island)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 360, height: 280)
                    .clipped()
            }

            VStack(alignment: .leading, spacing: 0) {
                Text(payload.displayName == "You" ? "My week \(payload.weekNumber)" : "\(payload.displayName), week \(payload.weekNumber)")
                    .font(Logbook.text(20, .semibold))
                    .foregroundStyle(StokeTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(payload.dateRange)
                    .font(Logbook.text(15))
                    .foregroundStyle(StokeTheme.inkMuted)
                    .padding(.top, 2)

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(payload.earned)")
                        .font(Logbook.text(64, .bold))
                        .foregroundStyle(StokeTheme.ink)
                    Text("of \(payload.target) points")
                        .font(Logbook.text(18))
                        .foregroundStyle(StokeTheme.inkMuted)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.top, 8)

                bar
                    .padding(.top, 2)

                Text(summary)
                    .font(Logbook.text(17, .medium))
                    .foregroundStyle(StokeTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)

                days
                    .padding(.top, 20)

                Image("Wordmark")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 34)
                    .accessibilityLabel("Stoke")
                    .padding(.top, 18)
            }
            .padding(24)
        }
        .frame(width: 360)
        .background(Logbook.paper)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var bar: some View {
        GeometryReader { space in
            ZStack(alignment: .leading) {
                Capsule().fill(StokeTheme.paceTrack.opacity(0.5))
                Capsule().fill(Logbook.seafoam)
                    .frame(width: space.size.width * min(max(payload.earnedFraction, 0), 1))
            }
        }
        .frame(height: 12)
    }

    /// "Goal met, 5 weeks in a row" over "3 landmarks built"
    private var summary: String {
        var first = goalMet ? "Goal met" : ""
        if payload.streak >= 2 {
            first += first.isEmpty ? "\(payload.streak) weeks in a row" : ", \(payload.streak) weeks in a row"
        }
        let built = payload.harborLandmarks > 0
            ? "\(payload.harborLandmarks) \(payload.harborLandmarks == 1 ? "landmark" : "landmarks") built"
            : "\(payload.harborBuilds) \(payload.harborBuilds == 1 ? "thing" : "things") built"
        return first.isEmpty ? built : "\(first)\n\(built)"
    }

    private var days: some View {
        HStack(spacing: 0) {
            ForEach(Array(payload.litDays.enumerated()), id: \.offset) { index, lit in
                VStack(spacing: 5) {
                    Text(index < payload.dayLetters.count ? payload.dayLetters[index] : "")
                        .font(Logbook.text(14, .medium))
                        .foregroundStyle(StokeTheme.inkMuted)
                    ZStack {
                        Circle()
                            .fill(lit ? AnyShapeStyle(Logbook.seafoam) : AnyShapeStyle(StokeTheme.paceTrack.opacity(0.5)))
                            .frame(width: 30, height: 30)
                        if lit {
                            InkIconView(.check, size: 16, color: .white, weight: 2)
                        }
                    }
                }
                if index < payload.litDays.count - 1 { Spacer(minLength: 0) }
            }
        }
    }
}

#if DEBUG
#Preview {
    StokeShareCardView(
        payload: StokeSharePayload(
            displayName: "Alex", weekNumber: 6, earned: 118, target: 104, percent: 113, streak: 5,
            dateRange: "Nov 23 – Nov 29", periodEndDay: Date(), issuedAt: Date(),
            harborBuilds: 4, harborLandmarks: 2, litDays: [true, true, false, true, true, true, false],
            dayLetters: ["S", "M", "T", "W", "T", "F", "S"], earnedFraction: 1.13
        )
    )
}
#endif
