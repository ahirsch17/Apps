import SwiftUI

/// Settings row for the natural voice: ready, downloading, or try again. No trip to the Settings app.
struct VoiceStatusRow: View {
    @ObservedObject private var library = VoiceLibrary.shared
    let language: Language

    private var pack: VoicePack { VoicePack.for(language) }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "waveform")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Parla.accent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text("Voice")
                    .font(Parla.uiBold(14))
                    .foregroundStyle(Parla.ink)
                Text(detail)
                    .font(Parla.ui(13))
                    .foregroundStyle(Parla.muted)
            }
            Spacer(minLength: 8)
            trailing
        }
        .accessibilityElement(children: .combine)
    }

    private var detail: String {
        switch library.state(for: language) {
        case .ready: return "Natural voice, on this iPhone"
        case .downloading(let p): return "Downloading · \(Int(p * 100))% of \(pack.megabytes) MB"
        case .installing: return "Almost ready…"
        case .missing: return "Downloads automatically · \(pack.megabytes) MB"
        case .failed: return "Couldn't download. Using the iPhone voice for now."
        }
    }

    @ViewBuilder private var trailing: some View {
        switch library.state(for: language) {
        case .ready:
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Parla.success)
        case .downloading, .installing:
            ProgressView()
        case .missing, .failed:
            Button("Download") { library.prepare(language) }
                .font(Parla.uiBold(14))
                .tint(Parla.accent)
        }
    }
}
