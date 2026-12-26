import SwiftUI
import UIKit

/// Health warning used during onboarding, and the source of the fix steps for `HealthHelpSheet`.
struct HealthAccessHelpCard: View {
    @Environment(\.openURL) private var openURL
    let problem: HealthProblem
    var onCheckAgain: (() -> Void)?
    var onFullCheck: (() -> Void)?

    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { expanded.toggle() }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "applewatch.slash")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(StokeTheme.terracottaDeep))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(StokeTheme.uiBold(14))
                            .foregroundStyle(.white)
                            .lineLimit(expanded ? 3 : 1)
                        if !expanded {
                            Text("Tap for fix steps")
                                .font(StokeTheme.ui(12))
                                .foregroundStyle(.white.opacity(0.65))
                        }
                    }
                    Spacer(minLength: 0)
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white.opacity(0.65))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if expanded {
                VStack(alignment: .leading, spacing: 10) {
                    Text(message)
                        .font(StokeTheme.ui(13))
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)

                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(steps.enumerated()), id: \.offset) { index, text in
                            step(index + 1, text)
                        }
                    }

                    HStack(spacing: 10) {
                        Button(action: openHealth) {
                            Text("Open Health")
                                .font(StokeTheme.uiBold(14))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(StokeTheme.buttonFill))
                                .foregroundStyle(.white)
                        }
                        if let onFullCheck {
                            Button(action: onFullCheck) {
                                Text("Full check")
                                    .font(StokeTheme.uiBold(14))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Capsule().fill(StokeTheme.parchment))
                                    .overlay(Capsule().stroke(StokeTheme.terracottaDeep.opacity(0.3), lineWidth: 1))
                                    .foregroundStyle(StokeTheme.terracottaDeep)
                            }
                        } else if let onCheckAgain {
                            Button(action: onCheckAgain) {
                                Text("Check again")
                                    .font(StokeTheme.uiBold(14))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Capsule().fill(StokeTheme.parchment))
                                    .overlay(Capsule().stroke(StokeTheme.terracottaDeep.opacity(0.3), lineWidth: 1))
                                    .foregroundStyle(StokeTheme.terracottaDeep)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 2)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.black.opacity(0.38))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(StokeTheme.terracotta.opacity(0.55), lineWidth: 1)
        )
    }

    init(problem: HealthProblem, onCheckAgain: (() -> Void)? = nil, onFullCheck: (() -> Void)? = nil) {
        self.problem = problem
        self.onCheckAgain = onCheckAgain
        self.onFullCheck = onFullCheck
    }

    var title: String {
        switch problem {
        case .stale(let last): return "No heart rate since \(last.formatted(.dateTime.month(.abbreviated).day()))"
        case .nothingAtAll: return "Can't see your heart rate"
        case .heartRateQuiet:
            return "Heart rate is quiet — lifts still count"
        case .watchHeartRatePaused:
            return "Watch stopped measuring heart rate"
        }
    }

    var message: String {
        switch problem {
        case .stale(let last):
            return "Health is connected, but nothing new since \(last.formatted(.dateTime.month(.abbreviated).day().hour().minute())). Wear the Watch and sync — later readings still count."
        case .nothingAtAll:
            return "Apple Health has no heart rate Stoke can read. Turn Heart Rate on for Stoke and sync your Watch."
        case .heartRateQuiet(_, let workout):
            if let workout {
                return "Stoke sees a workout from \(workout.formatted(.dateTime.month(.abbreviated).day().hour().minute())). Recorded lifts still move your week even when continuous heart rate is sparse — confirm Heart Rate + Workouts are on for Stoke in Health."
            }
            return "Your Watch is syncing to this iPhone (resting heart rate is fresh), but continuous heart rate looks quiet. Lifts still count. Open Heart Rate on the Watch once, then pull to refresh."
        case .watchHeartRatePaused(let last, _):
            let since = last.map { "Last automatic heart rate: \($0.formatted(.dateTime.month(.abbreviated).day()))." } ?? "No automatic heart rate in Health."
            return "\(since) Your Watch is still sending steps — so this isn't a sync failure. Background heart rate is paused on the Watch (Low Power Mode is the usual cause). Opening the Heart Rate app forces one reading; turning Low Power Mode off brings continuous measuring back. A live session from the Stoke Watch app keeps the sensor on regardless."
        }
    }

    var steps: [String] {
        switch problem {
        case .stale:
            return [
                "Health → profile → Apps → Stoke → Heart Rate ON (Turn On All)",
                "Open the Health app on the iPhone once so the Watch can sync",
                "On the Watch, open Heart Rate once, then pull to refresh in Stoke",
            ]
        case .nothingAtAll:
            return [
                "Health → profile → Apps → Stoke → Turn On All",
                "Confirm Watch is connected",
            ]
        case .heartRateQuiet:
            return [
                "Health → profile → Apps → Stoke → Heart Rate + Workouts on",
                "Open Health on the iPhone once (that kicks a Watch sync)",
                "Pull to refresh on Home",
            ]
        case .watchHeartRatePaused:
            return [
                "On the Watch: swipe up Control Center → turn OFF Low Power Mode",
                "iPhone Watch app → My Watch → Passcode → Wrist Detection ON",
                "iPhone Watch app → Privacy → Heart Rate + Fitness Tracking ON",
                "Wear the Watch snug; open Heart Rate once to wake the sensor, then leave it",
            ]
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("\(number)")
                .font(StokeTheme.uiBold(11))
                .foregroundStyle(.white)
                .frame(width: 18, height: 18)
                .background(Circle().fill(StokeTheme.terracotta))
            Text(text)
                .font(StokeTheme.ui(13))
                .foregroundStyle(.white.opacity(0.9))
        }
    }

    private func openHealth() {
        guard let health = URL(string: "x-apple-health://") else { return }
        openURL(health) { opened in
            if !opened, let settings = URL(string: UIApplication.openSettingsURLString) {
                openURL(settings)
            }
        }
    }
}
