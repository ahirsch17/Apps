import SwiftUI

/// The picture someone sends: the week's ring, the percent of their own goal, the streak,
/// and which days they lit. Built from the same pieces as Home so it looks like the app.
struct StokeShareCardView: View {
    let payload: StokeSharePayload

    private var goalMet: Bool { payload.percent >= 100 }

    var body: some View {
        ZStack {
            Logbook.paper

            VStack(spacing: 0) {
                header
                    .padding(.top, 26)

                WeekProgressRingView(
                    actualFraction: payload.earnedFraction,
                    paceDisplayFraction: 0,
                    weekPoints: payload.earned,
                    periodTarget: payload.target,
                    dark: false
                )
                .frame(width: 200, height: 200)
                .padding(.top, 10)

                VStack(spacing: 4) {
                    Text(payload.displayName)
                        .font(Logbook.text(26, .semibold))
                        .foregroundStyle(StokeTheme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(payload.percent)%")
                            .font(Logbook.text(40, .bold))
                            .foregroundStyle(goalMet ? StokeTheme.sageDeep : StokeTheme.terracottaDeep)
                            .minimumScaleFactor(0.6)
                            .lineLimit(1)
                        Text("of weekly goal")
                            .font(Logbook.text(15, .semibold))
                            .foregroundStyle(StokeTheme.inkMuted)
                    }
                }
                .padding(.top, 6)

                chips
                    .padding(.top, 12)

                embers
                    .padding(.top, 16)

                Spacer(minLength: 8)

                Text("Stoke \(payload.stampMark)")
                    .font(Logbook.text(13, .medium))
                    .foregroundStyle(StokeTheme.inkMuted)
                    .padding(.bottom, 18)
            }
            .padding(.horizontal, 24)
        }
        .frame(width: 360, height: 560)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var header: some View {
        VStack(spacing: 3) {
            Text("Week \(payload.weekNumber)")
                .font(Logbook.text(13, .bold))
                .foregroundStyle(StokeTheme.terracottaDeep)
            Text(payload.dateRange)
                .font(Logbook.text(15, .semibold))
                .foregroundStyle(StokeTheme.ink)
        }
    }

    private var chips: some View {
        HStack(spacing: 8) {
            if payload.streak >= 2 {
                chip(icon: "flame.fill", text: "\(payload.streak) weeks in a row", tint: StokeTheme.terracottaDeep)
            }
            if payload.harborLandmarks > 0 {
                chip(
                    icon: "building.columns.fill",
                    text: "\(payload.harborLandmarks) \(payload.harborLandmarks == 1 ? "landmark" : "landmarks")",
                    tint: StokeTheme.sageDeep
                )
            } else {
                chip(
                    icon: "hammer.fill",
                    text: "\(payload.harborBuilds) harbor \(payload.harborBuilds == 1 ? "build" : "builds")",
                    tint: StokeTheme.sageDeep
                )
            }
        }
    }

    private func chip(icon: String, text: String, tint: Color) -> some View {
        Label(text, systemImage: icon)
            .font(Logbook.text(13, .bold))
            .foregroundStyle(tint)
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background(Capsule().fill(Logbook.paperDeep))
    }

    private var embers: some View {
        HStack(spacing: 10) {
            ForEach(Array(payload.litDays.enumerated()), id: \.offset) { index, lit in
                VStack(spacing: 5) {
                    Text(index < payload.dayLetters.count ? payload.dayLetters[index] : "")
                        .font(Logbook.text(13, .bold))
                        .foregroundStyle(StokeTheme.inkMuted)
                    ZStack {
                        Circle()
                            .fill(
                                lit
                                    ? AnyShapeStyle(Logbook.seafoam)
                                    : AnyShapeStyle(StokeTheme.paceTrack.opacity(0.5))
                            )
                            .frame(width: 30, height: 30)
                        if lit {
                            InkIconView(.plank, size: 16, color: .white, weight: 1.8)
                        }
                    }
                }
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
