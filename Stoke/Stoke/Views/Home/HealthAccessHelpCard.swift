import SwiftUI
import UIKit

/// Health warning used during onboarding, and the source of the fix steps for `HealthHelpSheet`.
struct HealthAccessHelpCard: View {
    @Environment(\.openURL) private var openURL
    let problem: HealthProblem
    var device: HealthDevice?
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
                                .font(StokeTheme.ui(13))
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

                    if problem == .nothingAtAll || band != nil {
                        Text(StokeLegal.trademarkNote)
                            .font(StokeTheme.ui(12))
                            .foregroundStyle(.white.opacity(0.8))
                            .fixedSize(horizontal: false, vertical: true)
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
                .fill(Logbook.ink)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(StokeTheme.terracotta.opacity(0.55), lineWidth: 1)
        )
    }

    /// Set when they wear something other than an Apple Watch.
    private var band: HealthDevice? { device == .appleWatch ? nil : device }

    init(problem: HealthProblem, device: HealthDevice? = nil, onCheckAgain: (() -> Void)? = nil, onFullCheck: (() -> Void)? = nil) {
        self.problem = problem
        self.device = device
        self.onCheckAgain = onCheckAgain
        self.onFullCheck = onFullCheck
    }

    var title: String {
        switch problem {
        case .stale(let last): return "No heart rate since \(last.formatted(.dateTime.month(.abbreviated).day()))"
        case .nothingAtAll: return "Can't see your heart rate"
        case .heartRateQuiet:
            return "Heart rate is quiet. Lifts still count."
        case .watchHeartRatePaused:
            return "Watch stopped measuring heart rate"
        }
    }

    var message: String {
        if let band { return "Nothing new from your \(band.name) has reached Apple Health. It counts as soon as it does." }
        switch problem {
        case .stale(let last):
            return "Health is connected, but nothing new since \(last.formatted(.dateTime.month(.abbreviated).day().hour().minute())). Wear the Watch and sync. Later readings still count."
        case .nothingAtAll:
            return "Apple Health has no heart rate Stoke can read. Turn Heart Rate on for Stoke, and sync your Watch or band."
        case .heartRateQuiet(_, let workout):
            if let workout {
                return "Stoke sees a workout from \(workout.formatted(.dateTime.month(.abbreviated).day().hour().minute())). Recorded lifts still move your week even when continuous heart rate is sparse. Check that Heart Rate and Workouts are on for Stoke in Health."
            }
            return "Your Watch is syncing to this iPhone (resting heart rate is fresh), but continuous heart rate looks quiet. Lifts still count. Open Heart Rate on the Watch once, then pull to refresh."
        case .watchHeartRatePaused(let last, _):
            let since = last.map { "Last automatic heart rate: \($0.formatted(.dateTime.month(.abbreviated).day()))." } ?? "No automatic heart rate in Health."
            return "\(since) Your Watch is still sending steps, so syncing works. Background heart rate is paused on the Watch (Low Power Mode is the usual cause). Opening the Heart Rate app forces one reading; turning Low Power Mode off brings continuous measuring back. A live session from the Stoke Watch app keeps the sensor on regardless."
        }
    }

    var steps: [String] {
        if let band { return band.syncSteps }
        switch problem {
        case .stale:
            return [
                "In Health, tap your picture, then Apps, then Stoke. Tap Turn On All.",
                "Leave Health open for a moment so the Watch can sync.",
                "Open Heart Rate on the Watch once, then pull down on Home.",
            ]
        case .nothingAtAll:
            return [
                "In Health, tap your picture, then Apps, then Stoke. Tap Turn On All.",
                "Apple Watch: check that it's connected.",
                "Garmin, Whoop, Hume or another band: turn on Apple Health in its app, then open that app so it syncs.",
            ]
        case .heartRateQuiet:
            return [
                "In Health, tap your picture, then Apps, then Stoke. Turn on Heart Rate and Workouts.",
                "Leave Health open for a moment so the Watch can sync.",
                "Pull down on Home.",
            ]
        case .watchHeartRatePaused:
            return [
                "On the Watch, press the side button and turn off Low Power Mode.",
                "In the Watch app on your iPhone, tap Passcode and turn on Wrist Detection.",
                "In the same app, tap Privacy and turn on Heart Rate and Fitness Tracking.",
                "Wear the Watch snug and open Heart Rate once.",
            ]
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("\(number)")
                .font(StokeTheme.uiBold(13))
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
