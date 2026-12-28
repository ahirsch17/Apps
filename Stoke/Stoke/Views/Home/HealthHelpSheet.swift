import SwiftUI
import UIKit

/// One line on Home. Never expands in place: the details open in `HealthHelpSheet`, so nothing above it moves.
struct HealthWarningBanner: View {
    let problem: HealthProblem
    var device: HealthDevice?
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                InkIconView(.warning, size: 18, color: Logbook.signal, weight: 1.8)
                Text(Self.headline(problem, device: device))
                    .font(Logbook.text(14, .medium))
                    .foregroundStyle(Logbook.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                Text("Fix")
                    .font(Logbook.text(14, .semibold))
                    .foregroundStyle(Logbook.signal)
                    .underline()
            }
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .top) { InkRule(color: Logbook.signal.opacity(0.6)) }
            .overlay(alignment: .bottom) { InkRule(color: Logbook.signal.opacity(0.6)) }
        }
        .buttonStyle(.plain)
        .accessibilityHint("Shows how to fix it")
    }

    static func headline(_ problem: HealthProblem, device: HealthDevice? = nil) -> String {
        if let device, device != .appleWatch { return "No heart rate from your \(device.name) lately." }
        switch problem {
        case .watchHeartRatePaused: return "Watch paused heart rate. Workouts still count."
        case .stale: return "No heart rate from the Watch lately."
        case .nothingAtAll: return "Stoke can't see your heart rate yet."
        case .heartRateQuiet: return "Heart rate's quiet. Lifts still count."
        }
    }
}

struct HealthHelpSheet: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    let problem: HealthProblem
    var device: HealthDevice?
    var onStartWatch: (() -> Void)?
    var onFullCheck: (() -> Void)?

    private var copy: HealthAccessHelpCard { HealthAccessHelpCard(problem: problem, device: device) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(Self.title(problem, device: device))
                    .font(Logbook.heading(28))
                    .foregroundStyle(Logbook.ink)
                    .fixedSize(horizontal: false, vertical: true)

                Text(Self.explanation(problem, device: device))
                    .font(Logbook.text(15))
                    .foregroundStyle(Logbook.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)

                if let onStartWatch {
                    Button {
                        dismiss()
                        onStartWatch()
                    } label: {
                        HStack(spacing: 8) {
                            InkIconView(.watch, size: 20, color: Logbook.paper)
                            Text("Start workout")
                        }
                        .frame(maxWidth: .infinity, minHeight: 50)
                    }
                    .buttonStyle(LogbookButtonStyle(kind: .signal))
                }

                LedgerSection("To fix it") {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(copy.steps.enumerated()), id: \.offset) { index, text in
                            HStack(alignment: .firstTextBaseline, spacing: 14) {
                                Text("\(index + 1).")
                                    .font(Logbook.heading(20))
                                    .foregroundStyle(Logbook.sea)
                                    .frame(minWidth: 24, alignment: .leading)
                                Text(text)
                                    .font(Logbook.text(15))
                                    .foregroundStyle(Logbook.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .overlay(alignment: .bottom) { InkRule() }
                        }
                    }
                }

                HStack(spacing: 10) {
                    Button(action: openHealth) {
                        Text("Open Health").frame(maxWidth: .infinity, minHeight: 46)
                    }
                    .buttonStyle(LogbookButtonStyle(kind: .outline))
                    if let onFullCheck {
                        Button {
                            dismiss()
                            onFullCheck()
                        } label: {
                            Text("Run full check").frame(maxWidth: .infinity, minHeight: 46)
                        }
                        .buttonStyle(LogbookButtonStyle(kind: .outline))
                    }
                }

                if problem == .nothingAtAll || (device != nil && device != .appleWatch) {
                    Text(StokeLegal.trademarkNote)
                        .font(Logbook.text(12))
                        .foregroundStyle(Logbook.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(22)
            .padding(.top, 8)
        }
        .background(PaperBackground())
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.light)
    }

    static func title(_ problem: HealthProblem, device: HealthDevice? = nil) -> String {
        if let device, device != .appleWatch { return "Your \(device.name) hasn't synced lately" }
        switch problem {
        case .watchHeartRatePaused: return "Your Watch stopped logging heart rate"
        case .stale: return "Heart rate stopped coming in"
        case .nothingAtAll: return "Stoke can't see your heart rate"
        case .heartRateQuiet: return "Heart rate is quiet"
        }
    }

    static func explanation(_ problem: HealthProblem, device: HealthDevice? = nil) -> String {
        if let device, device != .appleWatch {
            return "Stoke reads your \(device.name) through Apple Health, and nothing new has arrived. Late workouts still count once they do."
        }
        switch problem {
        case .watchHeartRatePaused:
            return "This is usually Low Power Mode. Your steps still sync, and starting a workout in Stoke turns the sensor back on."
        case .stale(let last):
            return "Last reading in Health: \(last.formatted(.dateTime.month(.abbreviated).day().hour().minute())). Late readings still count when they land. Starting a workout skips the wait."
        case .nothingAtAll:
            return "Stoke earns points from heart rate and workouts in Apple Health, and none are visible yet. Turn on Heart Rate for Stoke in Health, or start a workout with an Apple Watch or a Bluetooth heart-rate band. Until then, your island waits and nothing counts against you."
        case .heartRateQuiet:
            return "The Watch syncs, but sends few heart rate readings. Workouts and lifts still move your week."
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

/// Older button kinds, drawn with the logbook styles.
struct HarborButtonStyle: ButtonStyle {
    enum Kind { case primary, glass, quiet, signal }
    var kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        LogbookButtonStyle(kind: logbookKind).makeBody(configuration: configuration)
    }

    private var logbookKind: LogbookButtonStyle.Kind {
        switch kind {
        case .primary: .ink
        case .signal: .signal
        case .glass: .outline
        case .quiet: .text
        }
    }
}
