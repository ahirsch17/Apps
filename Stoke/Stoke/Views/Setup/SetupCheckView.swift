import SwiftUI
import UIKit

/// "Check my setup": confirms Stoke can see your heart rate before you rely on it for a workout.
struct SetupCheckView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var model = SetupCheckModel()
    @State private var liveTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    if let report = model.report {
                        verdictCard(report)
                        ForEach(report.items) { item in itemCard(item) }
                    } else if model.isChecking {
                        ProgressView().frame(maxWidth: .infinity).padding(.top, 20)
                    }
                    if model.report?.device?.canGoLive ?? true { liveTestCard }
                    Button {
                        Task { await model.runCheck() }
                    } label: {
                        Label(model.report == nil ? "Run check" : "Check again", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity, minHeight: 50)
                    }
                    .buttonStyle(LogbookButtonStyle(kind: .signal))
                    .disabled(model.isChecking)
                    Text(StokeLegal.trademarkNote)
                        .font(Logbook.text(12))
                        .foregroundStyle(StokeTheme.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
            }
            .background(StokeTheme.cream.ignoresSafeArea())
            .islandTitle("Check my setup")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { liveTask?.cancel(); dismiss() }.fontWeight(.semibold)
                }
            }
            .task { await model.runCheck() }
            .onDisappear { liveTask?.cancel() }
        }
    }

    private var header: some View {
        Text("Run this before a workout, or right after one that didn't show up. It takes a few seconds.")
            .font(Logbook.text(15))
            .foregroundStyle(StokeTheme.inkMuted)
    }

    /// Text alone is a small target.
    private func tapText(_ text: String) -> some View {
        Text(text).frame(minHeight: 44).contentShape(Rectangle())
    }

    private func verdictCard(_ report: SetupCheckReport) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon(report.verdict)).font(.title2).foregroundStyle(color(report.verdict))
            Text(report.summary).font(Logbook.heading(18)).foregroundStyle(StokeTheme.ink)
            Spacer(minLength: 0)
        }
        .padding(16)
        .floatingPanel(fill: Logbook.paperDeep)
    }

    private func itemCard(_ item: SetupCheckItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: icon(item.status)).foregroundStyle(color(item.status))
                Text(item.title).font(Logbook.heading(17)).foregroundStyle(StokeTheme.ink)
            }
            Text(item.detail).font(Logbook.text(13)).foregroundStyle(StokeTheme.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
            if !item.steps.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(item.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(index + 1)")
                                .font(.caption2.weight(.bold)).foregroundStyle(.white)
                                .frame(width: 18, height: 18).background(Circle().fill(color(item.status)))
                            Text(step).font(Logbook.text(13)).foregroundStyle(StokeTheme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(.top, 2)
                if item.id == "health" || item.id == "workouts" {
                    Button {
                        if let url = URL(string: "x-apple-health://") { openURL(url) }
                    } label: { tapText("Open Health") }
                    .font(Logbook.text(13, .bold)).foregroundStyle(StokeTheme.terracottaDeep)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .floatingPanel()
        .shadow(color: StokeTheme.ink.opacity(0.05), radius: 8, y: 2)
    }

    /// Set when they wear something other than an Apple Watch.
    private var band: HealthDevice? { model.report?.device.flatMap { $0 == .appleWatch ? nil : $0 } }
    private var wornName: String { band?.name ?? (model.report?.device == .appleWatch ? "Watch" : "Watch or band") }

    private var liveTestIntro: LocalizedStringKey {
        if let band { return "Connect your \(band.name) on Home with **Connect a band**, then start the test. Stoke will watch for a reading to arrive." }
        return "Put your Watch on, open the **Heart Rate** app on it, and tap Start. With a band, connect it on Home first. Stoke will watch for the reading to arrive."
    }

    private var liveTestFixes: [String] {
        let open = "Keep the iPhone unlocked and Stoke open, then try again"
        if let band { return ["Check that heart rate broadcast is on for your \(band.name)", open] }
        return ["Apple Watch: check the Watch app shows it as connected", "Band: check that heart rate broadcast is on", open]
    }

    private var liveTestCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Live test", systemImage: band == nil ? "applewatch.watchface" : "heart.fill")
                .font(Logbook.text(15, .bold)).foregroundStyle(StokeTheme.terracottaDeep)
            switch model.liveTest {
            case .idle:
                Text(liveTestIntro)
                    .font(Logbook.text(13)).foregroundStyle(StokeTheme.ink)
                Button { startLive() } label: { tapText("Start live test") }
                    .font(Logbook.text(15, .bold)).foregroundStyle(StokeTheme.terracottaDeep)
            case .waiting(let left):
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Waiting for a reading from your \(wornName)… \(left)s").font(Logbook.text(13)).foregroundStyle(StokeTheme.ink)
                }
                Button { liveTask?.cancel(); model.cancelLiveTest() } label: { tapText("Cancel") }
                    .font(Logbook.text(13)).foregroundStyle(StokeTheme.inkMuted)
            case .success(let bpm, let age):
                Label("Got it: \(bpm) bpm, \(age). Your \(wornName) is recording and Stoke can see it.", systemImage: "checkmark.circle.fill")
                    .font(Logbook.text(13, .semibold)).foregroundStyle(StokeTheme.sageDeep)
            case .failed:
                Label("No reading arrived in 2 minutes. A workout wouldn't have counted right now.", systemImage: "xmark.octagon.fill")
                    .font(Logbook.text(13, .semibold)).foregroundStyle(.red)
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(liveTestFixes, id: \.self) { Text("• \($0)") }
                }
                .font(Logbook.text(13)).foregroundStyle(StokeTheme.ink)
                Button("Try again") { startLive() }
                    .font(Logbook.text(15, .bold)).foregroundStyle(StokeTheme.terracottaDeep)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .floatingPanel()
        .shadow(color: StokeTheme.ink.opacity(0.05), radius: 8, y: 2)
    }

    private func startLive() {
        liveTask?.cancel()
        liveTask = Task { await model.runLiveTest() }
    }

    private func icon(_ status: SetupCheckItem.Status) -> String {
        switch status {
        case .good: return "checkmark.circle.fill"
        case .info: return "info.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .problem: return "xmark.octagon.fill"
        }
    }

    private func color(_ status: SetupCheckItem.Status) -> Color {
        switch status {
        case .good: return StokeTheme.sageDeep
        case .info: return StokeTheme.inkMuted
        case .warning: return Color.orange
        case .problem: return Color.red
        }
    }
}
