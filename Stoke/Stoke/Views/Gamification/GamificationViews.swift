import SwiftUI

struct BadgeCabinetView: View {
    let badgesEarned: Int
    let currentBadgeIndex: Int
    let tilesCompleted: Int
    let tilesRequired: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(BadgeCycle.badgeTitle(earnedCount: badgesEarned))
                        .font(Logbook.heading(18))
                    Text("Hit \(tilesRequired) weekly goals")
                        .font(Logbook.text(13))
                        .foregroundStyle(StokeTheme.inkMuted)
                }
                Spacer()
                Text("\(tilesCompleted)/\(tilesRequired)")
                    .font(Logbook.heading(18))
                    .monospacedDigit()
                    .foregroundStyle(StokeTheme.terracottaDeep)
            }

            HStack(spacing: 8) {
                ForEach(0..<tilesRequired, id: \.self) { index in
                    tile(index: index)
                }
            }

            if badgesEarned > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "seal.fill")
                        .foregroundStyle(StokeTheme.sageDeep)
                    Text("\(badgesEarned) badge\(badgesEarned == 1 ? "" : "s") earned")
                        .font(Logbook.text(12))
                        .foregroundStyle(StokeTheme.inkMuted)
                }
            }
        }
    }

    @ViewBuilder
    private func tile(index: Int) -> some View {
        let filled = index < tilesCompleted
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(filled ? Logbook.grass : Logbook.paperDeep)
            .overlay { RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Logbook.ink, lineWidth: 2) }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .overlay {
                if filled {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                } else {
                    Text("\(index + 1)")
                        .font(Logbook.text(13, .medium))
                        .foregroundStyle(StokeTheme.inkMuted)
                }
            }
    }
}

struct MilestoneBadgesRow: View {
    let milestones: [MilestoneBadge]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(milestones) { badge in
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(badge.earned ? Logbook.rope : Logbook.paper)
                                .overlay { Circle().strokeBorder(Logbook.ink.opacity(badge.earned ? 1 : 0.35), lineWidth: 2) }
                                .frame(width: 44, height: 44)
                            Image(systemName: badge.systemImage)
                                .accessibilityHidden(true)
                                .font(.body)
                                .foregroundStyle(badge.earned ? Logbook.ink : StokeTheme.inkMuted.opacity(0.7))
                        }
                        Text(badge.title)
                            .font(Logbook.text(13, .medium))
                            .foregroundStyle(badge.earned ? StokeTheme.ink : StokeTheme.inkMuted)
                            .multilineTextAlignment(.center)
                            .frame(width: 84)
                            .accessibilityValue(badge.earned ? "earned" : "not yet")
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }
}

struct WeekRecapCardView: View {
    let recap: WeekRecapRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Week \(recap.weekNumber) recap")
                    .font(.headline)
                Spacer()
                Text(recap.metTarget ? "Goal met" : "Missed")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(recap.metTarget ? StokeTheme.sage : StokeTheme.inkMuted)
            }

            Text(recap.summary)
                .font(.subheadline)
                .foregroundStyle(StokeTheme.ink)

            HStack(spacing: 16) {
                Label("\(Int(recap.pointsEarned.rounded())) pts", systemImage: "circle.fill")
            }
            .font(Logbook.text(12))
            .foregroundStyle(StokeTheme.inkMuted)
        }
        .padding(.vertical, 4)
    }
}

struct StreakSummaryView: View {
    let consecutiveWeeks: Int
    let bestStreak: Int

    var body: some View {
        HStack(spacing: 0) {
            statBlock(value: "\(consecutiveWeeks)", label: "Goal streak", icon: "flame.fill")
            Divider().frame(height: 36)
            statBlock(value: "\(bestStreak)", label: "Best streak", icon: "trophy.fill")
        }
        .padding(.vertical, 4)
    }

    private func statBlock(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .accessibilityHidden(true)
                    .font(.caption2)
                    .foregroundStyle(StokeTheme.terracottaDeep)
                Text(value)
                    .font(Logbook.display(28, relativeTo: .title2))
                    .monospacedDigit()
            }
            Text(label)
                .font(Logbook.text(13))
                .foregroundStyle(StokeTheme.inkMuted)
        }
        .frame(maxWidth: .infinity)
    }
}
