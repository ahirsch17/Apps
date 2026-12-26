import SwiftUI

/// The picture someone sends: the week's ring, the percent of their own goal, the streak,
/// and which days they lit. Built from the same pieces as Home so it looks like the app.
struct StokeShareCardView: View {
    let payload: StokeSharePayload

    private var goalMet: Bool { payload.percent >= 100 }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.99, green: 0.96, blue: 0.91), StokeTheme.cream],
                startPoint: .top,
                endPoint: .bottom
            )
            RadialGradient(
                colors: [StokeTheme.emberTop.opacity(0.25), .clear],
                center: .init(x: 0.5, y: 0.3),
                startRadius: 0,
                endRadius: 280
            )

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
                        .font(.system(size: 26, weight: .semibold, design: .serif))
                        .foregroundStyle(StokeTheme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(payload.percent)%")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundStyle(goalMet ? StokeTheme.sageDeep : StokeTheme.terracottaDeep)
                            .minimumScaleFactor(0.6)
                            .lineLimit(1)
                        Text("of weekly goal")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(StokeTheme.inkMuted)
                    }
                }
                .padding(.top, 6)

                chips
                    .padding(.top, 12)

                embers
                    .padding(.top, 16)

                Spacer(minLength: 8)

                Text("Shared from Stoke · \(payload.stampMark)")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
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
            Text("WEEK \(payload.weekNumber)")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .tracking(2.4)
                .foregroundStyle(StokeTheme.terracottaDeep)
            Text(payload.dateRange)
                .font(.system(size: 15, weight: .semibold, design: .serif))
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
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundStyle(tint)
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color.white))
            .overlay(Capsule().stroke(tint.opacity(0.25), lineWidth: 1))
    }

    private var embers: some View {
        HStack(spacing: 10) {
            ForEach(Array(payload.litDays.enumerated()), id: \.offset) { index, lit in
                VStack(spacing: 5) {
                    Text(index < payload.dayLetters.count ? payload.dayLetters[index] : "")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(StokeTheme.inkMuted)
                    ZStack {
                        Circle()
                            .fill(
                                lit
                                    ? AnyShapeStyle(LinearGradient(
                                        colors: [StokeTheme.emberTop, StokeTheme.emberBottom],
                                        startPoint: .top, endPoint: .bottom))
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
