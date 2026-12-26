import SwiftUI

struct LiveSessionView: View {
    @Environment(LiveSessionManager.self) private var manager

    private let ember = Color(red: 1.0, green: 0.62, blue: 0.30)

    var body: some View {
        VStack(spacing: 10) {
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
        VStack(spacing: 10) {
            Text("STOKE")
                .font(.system(size: 20, weight: .bold, design: .serif))
            Text("Points count every few seconds while a session runs.")
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button {
                Task { await manager.start() }
            } label: {
                Label("Start", systemImage: "flame.fill")
                    .frame(maxWidth: .infinity)
            }
            .tint(ember)
            if case .failed(let message) = manager.phase {
                Text(message)
                    .font(.caption2)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var running: some View {
        VStack(spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(manager.bpm.map(String.init) ?? "--")
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Image(systemName: "heart.fill")
                    .foregroundStyle(.red)
                    .symbolEffect(.pulse, isActive: manager.bpm != nil)
            }
            if let startedAt = manager.startedAt {
                Text(startedAt, style: .timer)
                    .font(.system(.title3, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(ember)
            }
            Label(
                manager.phoneConnected ? "Sending to iPhone" : "Saving to Health",
                systemImage: manager.phoneConnected ? "iphone.radiowaves.left.and.right" : "heart.text.square"
            )
            .font(.caption2)
            .foregroundStyle(.secondary)
            Button(role: .destructive) {
                Task { await manager.stop() }
            } label: {
                Text("End").frame(maxWidth: .infinity)
            }
            .disabled(manager.phase == .ending)
        }
    }
}
