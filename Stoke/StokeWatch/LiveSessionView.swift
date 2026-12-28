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
                        .font(.custom("LilitaOne", fixedSize: 46))
                        .foregroundStyle(ember)
                    Text("\(done.points == 1 ? "point" : "points") in \(done.minutes) min")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Image("Wordmark")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 38)
                        .accessibilityLabel("Stoke")
                }
                if let week = manager.weekPoints, let target = manager.profile?.weekTarget {
                    weekLine(week, of: target)
                }
                Button {
                    Task { await manager.start() }
                } label: {
                    Label("Start", systemImage: "play.fill")
                        .font(.custom("LilitaOne", size: 22, relativeTo: .title3))
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(WatchChunkyButton(fill: Color(red: 0.13, green: 0.52, blue: 0.29), edge: Color(red: 0.05, green: 0.28, blue: 0.15)))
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
            // Scrolls on the smallest watches instead of squeezing the text.
            ScrollView {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(manager.bpm.map(String.init) ?? "––")
                            .font(.custom("LilitaOne", fixedSize: 42))
                            .contentTransition(.numericText())
                            // The timer beside it takes all the width it can get; the heart rate is never the one to give way.
                            .fixedSize()
                        Image(systemName: "heart.fill")
                            .font(.caption2)
                            .foregroundStyle(.red)
                            .symbolEffect(.pulse, isActive: manager.bpm != nil)
                        Spacer(minLength: 0)
                        VStack(alignment: .trailing, spacing: 0) {
                            // Tenths matter while the first points come in; later there's no room for them.
                            Text(manager.sessionPoints < 10 ? LiveSessionSummary.pointsText(manager.sessionPoints) : "+\(Int(manager.sessionPoints))")
                                .font(.custom("LilitaOne", size: 26, relativeTo: .title2))
                                .foregroundStyle(ember)
                                .contentTransition(.numericText())
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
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
                    if let built = manager.justBuilt {
                        Label(built, systemImage: "checkmark.circle.fill")
                            .font(.custom("LilitaOne", size: 17, relativeTo: .headline))
                            .foregroundStyle(sea)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .transition(.scale.combined(with: .opacity))
                    } else if let next = manager.nextUp {
                        HStack {
                            Text(next.name).font(.custom("LilitaOne", size: 17, relativeTo: .headline)).lineLimit(1).minimumScaleFactor(0.7)
                            Spacer(minLength: 4)
                            if let minutes = next.minutes { Text("\(minutes) min").foregroundStyle(.secondary) }
                        }
                        .font(.system(.headline, design: .rounded))
                    }
                    if let week = manager.weekPoints, let target = manager.profile?.weekTarget {
                        weekLine(week, of: target)
                    }
                    Button(role: .destructive) {
                        Task { await manager.stop() }
                    } label: {
                        Text("End").font(.custom("LilitaOne", size: 17, relativeTo: .headline)).frame(maxWidth: .infinity, minHeight: 30)
                    }
                    .buttonStyle(WatchChunkyButton(fill: Color(red: 0.62, green: 0.16, blue: 0.14), edge: Color(red: 0.34, green: 0.07, blue: 0.06)))
                    .disabled(manager.phase == .ending)
                }
            }
        }
    }

    @ViewBuilder private var progress: some View {
        if manager.bpm == nil {
            row("Finding your heart rate", "", fraction: 0, tint: .gray)
        } else if let warmUp = manager.warmUp, (manager.summary?.pointsPerMinute ?? 0) <= 0.05 {
            row("Warming up", "\(warmUp.bpmToGo) to Easy", fraction: warmUp.fraction, tint: sea)
        } else if let summary = manager.summary {
            let done = summary.sessionPoints - summary.sessionPoints.rounded(.down)
            row(summary.band?.title ?? "", "+\(Int(summary.pointsPerMinute.rounded())) a min", fraction: done, tint: ember)
        }
    }

    private func row(_ title: String, _ detail: String, fraction: Double, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(title).font(.custom("LilitaOne", size: 16, relativeTo: .caption))
                Spacer(minLength: 4)
                Text(detail).foregroundStyle(tint)
            }
            .font(.caption)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            let f = min(max(fraction, 0), 1)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(tint.opacity(0.25))
                    Capsule().fill(tint).frame(width: f > 0 ? max(proxy.size.width * f, 12) : 0)
                    Capsule().strokeBorder(tint, lineWidth: 1.5)
                }
            }
            .frame(height: 12)
            .accessibilityElement()
            .accessibilityValue("\(Int((f * 100).rounded())) percent")
        }
        .animation(.easeOut(duration: 0.4), value: fraction)
    }

    private func weekLine(_ week: Int, of target: Int) -> some View {
        Text(week >= target ? "\(week) this week, goal met" : "\(week) of \(target) this week")
            .font(.footnote)
            .monospacedDigit()
            .foregroundStyle(week >= target ? sea : .secondary)
    }
}

/// A chunky button whose bottom edge compresses when pressed.
private struct WatchChunkyButton: ButtonStyle {
    var fill: Color
    var edge: Color

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        configuration.label
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .background(shape.fill(fill))
            .offset(y: configuration.isPressed ? 3 : 0)
            .background(shape.fill(edge).offset(y: 4))
            .padding(.bottom, 4)
            .contentShape(Rectangle())
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}
