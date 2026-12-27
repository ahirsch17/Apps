import SwiftUI
import WatchConnectivity

@main
struct HyroxPaceiOSApp: App {
    var body: some Scene {
        WindowGroup {
            PlanView()
                .preferredColorScheme(.dark)
        }
    }
}

/// The whole race on one page: the finish time, then every station with who does which part.
struct PlanView: View {
    @StateObject private var watch = WatchStatus()
    @State private var showInstall = false

    private let stations = RacePlan.stations

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                    .padding(.bottom, 28)
                ForEach(stations) { station in
                    if station.isRun { RunRow(station: station) } else { StationRow(station: station) }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(Color.black.ignoresSafeArea())
        .foregroundStyle(.white)
        .overlay(alignment: .top) {
            // Keeps the list from sliding under the clock.
            Color.clear.frame(height: 0).background(Color.black.ignoresSafeArea(edges: .top))
        }
        .safeAreaInset(edge: .bottom) {
            if !watch.installed { installButton }
        }
        .sheet(isPresented: $showInstall) {
            InstallSheet()
                .presentationDetents([.height(380)])
                .presentationBackground(Color(white: 0.09))
        }
        .onAppear { watch.start() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(ProgressFormatting.formatClock(RacePlan.targetFinishSeconds))
                .font(.system(size: 92, weight: .black).width(.condensed))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .foregroundStyle(RaceStyle.alex)
                .accessibilityLabel("Target finish \(ProgressFormatting.formatClock(RacePlan.targetFinishSeconds))")
            CourseStrip(stations: stations)
                .frame(height: 30)
            HStack(spacing: 18) {
                key("Alex", RaceStyle.alex)
                key("Ty", RaceStyle.ty)
                key("Both run", RaceStyle.run)
            }
        }
    }

    private func key(_ name: String, _ color: Color) -> some View {
        HStack(spacing: 7) {
            RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 14, height: 14)
            Text(name).font(.subheadline.weight(.semibold))
        }
    }

    private var installButton: some View {
        Button { showInstall = true } label: {
            Label("Put it on your Watch", systemImage: "applewatch")
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(RaceStyle.alex, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .foregroundStyle(.black)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Color.black)
    }
}

/// The race drawn to scale: each block is as wide as the time it takes, colored by who's working.
private struct CourseStrip: View {
    let stations: [Station]

    var body: some View {
        GeometryReader { geo in
            let gap: CGFloat = 2
            let total = stations.reduce(0) { $0 + $1.targetDurationSeconds }
            let usable = geo.size.width - gap * CGFloat(stations.count - 1)
            HStack(spacing: gap) {
                ForEach(stations) { station in
                    let width = usable * station.targetDurationSeconds / total
                    SplitBar(station: station)
                        .frame(width: width, height: station.isRun ? 12 : 30)
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                }
            }
            .frame(height: geo.size.height)
        }
        .accessibilityHidden(true)
    }
}

/// One station's work, divided between the two athletes.
private struct SplitBar: View {
    let station: Station
    var labeled = false

    var body: some View {
        let parts = station.resolvedSegments
        GeometryReader { geo in
            if parts.isEmpty {
                RaceStyle.run
            } else {
                HStack(spacing: 0) {
                    ForEach(parts.indices, id: \.self) { i in
                        RaceStyle.color(for: parts[i].athlete)
                            .frame(width: geo.size.width * parts[i].amount / parts.reduce(0) { $0 + $1.amount })
                            .overlay {
                                if labeled, parts.count <= 6 {
                                    Text(ProgressFormatting.formatSegmentAmount(parts[i], unit: station.unit))
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(.black)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.6)
                                }
                            }
                    }
                }
            }
        }
    }
}

private struct RunRow: View {
    let station: Station

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "figure.run")
                .frame(width: 36)
            Text(station.name)
            Spacer()
            Text(ProgressFormatting.formatClock(station.targetDurationSeconds)).monospacedDigit()
        }
        .font(.body.weight(.medium))
        .foregroundStyle(RaceStyle.run)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}

private struct StationRow: View {
    let station: Station

    /// "Alex 5m, Ty 5m, repeat" when the pieces are too small to label on the bar.
    private var pattern: String? {
        let parts = station.resolvedSegments
        guard parts.count > 6 else { return nil }
        let alternates = parts.indices.dropFirst(2).allSatisfy {
            parts[$0].athlete == parts[$0 - 2].athlete && parts[$0].amount == parts[$0 - 2].amount
        }
        guard alternates else { return nil }
        return parts.prefix(2)
            .map { "\($0.athlete) \(ProgressFormatting.formatSegmentAmount($0, unit: station.unit))" }
            .joined(separator: ", ") + ", repeat"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                Image(systemName: RaceStyle.symbol(for: station))
                    .font(.system(size: 22, weight: .semibold))
                    .frame(width: 36)
                Text(station.name)
                    .font(.system(size: 30, weight: .black).width(.condensed))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer()
                Text(ProgressFormatting.formatClock(station.targetDurationSeconds))
                    .font(.title3.weight(.bold))
                    .monospacedDigit()
            }
            SplitBar(station: station, labeled: true)
                .frame(height: 34)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            if let pattern {
                Text(pattern)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .padding(16)
        .background(Color(white: 0.11), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var spoken: String {
        let split = pattern ?? station.segments
            .map { "\($0.athlete) \(ProgressFormatting.formatSegmentAmount($0, unit: station.unit))" }.joined(separator: ", ")
        return "\(station.name), \(ProgressFormatting.formatClock(station.targetDurationSeconds)). \(split)"
    }
}

private struct InstallSheet: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("On your iPhone")
                .font(.system(size: 34, weight: .black).width(.condensed))
            step("applewatch", "Open the Watch app")
            step("arrow.down", "Scroll to Available Apps")
            step("plus", "Tap Install by HyroxPace")
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(28)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func step(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.black)
                .frame(width: 48, height: 48)
                .background(RaceStyle.alex, in: Circle())
            Text(text).font(.title3.weight(.semibold))
        }
    }
}

/// Knows whether the watch app is already installed, so the button only shows when it's needed.
final class WatchStatus: NSObject, ObservableObject, WCSessionDelegate {
    @Published var installed = false

    func start() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    private func refresh(_ session: WCSession) {
        let now = session.isPaired && session.isWatchAppInstalled
        DispatchQueue.main.async { self.installed = now }
    }

    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) { refresh(session) }
    func sessionWatchStateDidChange(_ session: WCSession) { refresh(session) }
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { session.activate() }
}
