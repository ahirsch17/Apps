import SwiftUI

struct LiveSessionView: View {
    @Environment(LiveSessionManager.self) private var manager

    private let ember = Color(red: 0.95, green: 0.69, blue: 0.20)
    private let sea = Color(red: 0.36, green: 0.80, blue: 0.52)

    var body: some View {
        Group {
            switch manager.phase {
            case .idle, .failed:
                idle
            case .starting:
                ProgressView("Starting")
            case .running, .ending:
                running
            }
        }
        .padding(.horizontal, 6)
    }

    private var idle: some View {
        ScrollView {
            VStack(spacing: 10) {
                if let done = manager.finished {
                    Text("+\(done.points)")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundStyle(ember)
                    Text("\(done.points == 1 ? "point" : "points") in \(done.minutes) min")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Stoke")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                }
                if let week = manager.weekPoints, let target = manager.profile?.weekTarget {
                    weekLine(week, of: target)
                }
                Button {
                    Task { await manager.start() }
                } label: {
                    Label("Start", systemImage: "play.fill")
                        .font(.system(.title3, design: .rounded, weight: .semibold))
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
                .tint(sea)
                if case .failed(let message) = manager.phase {
                    Text("Couldn't start. \(message)")
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                } else if manager.profile == nil {
                    Text("Open Stoke on your iPhone once to see points here.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
    }

    private var running: some View {
        // Once a second so the countdown to the next point moves between readings.
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(manager.bpm.map(String.init) ?? "––")
                        .font(.system(size: 46, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                    Image(systemName: "heart.fill")
                        .foregroundStyle(.red)
                        .symbolEffect(.pulse, isActive: manager.bpm != nil)
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(LiveSessionSummary.pointsText(manager.sessionPoints))
                            .font(.system(.title2, design: .rounded, weight: .bold))
                            .foregroundStyle(ember)
                            .contentTransition(.numericText())
                        if let startedAt = manager.startedAt {
                            Text(startedAt, style: .timer)
                                .font(.system(.caption, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                }
                progress
                if let week = manager.weekPoints, let target = manager.profile?.weekTarget {
                    weekLine(week, of: target)
                }
                Button(role: .destructive) {
                    Task { await manager.stop() }
                } label: {
                    Text("End").frame(maxWidth: .infinity)
                }
                .controlSize(.small)
                .disabled(manager.phase == .ending)
            }
        }
    }

    @ViewBuilder private var progress: some View {
        if manager.bpm == nil {
            row("Finding your heart rate", "", fraction: 0, tint: .gray)
        } else if let warmUp = manager.warmUp {
            row("Warming up", "\(warmUp.bpmToGo) to Easy", fraction: warmUp.fraction, tint: sea)
        } else if let summary = manager.summary {
            let done = summary.sessionPoints - summary.sessionPoints.rounded(.down)
            row(summary.band?.title ?? "", "+\(Int(summary.pointsPerMinute.rounded())) a min", fraction: done, tint: ember)
        }
    }

    private func row(_ title: String, _ detail: String, fraction: Double, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(title).fontWeight(.semibold)
                Spacer(minLength: 4)
                Text(detail).foregroundStyle(tint)
            }
            .font(.caption)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            ProgressView(value: min(max(fraction, 0), 1)).tint(tint)
        }
        .animation(.easeOut(duration: 0.4), value: fraction)
    }

    private func weekLine(_ week: Int, of target: Int) -> some View {
        Text("\(week) of \(target) this week")
            .font(.footnote)
            .monospacedDigit()
            .foregroundStyle(week >= target ? sea : .secondary)
    }
}
