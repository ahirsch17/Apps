import SwiftUI

/// Settings row for the natural voice: ready, downloading, waiting for Wi-Fi, or try again.
struct VoiceStatusRow: View {
    @ObservedObject private var library = VoiceLibrary.shared
    let language: Language
    @State private var askCellular = false

    private var pack: VoicePack { VoicePack.for(language) }
    private var state: VoiceLibrary.State { library.state(for: language) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "waveform")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Parla.accent)
                    .frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Natural voice")
                        .font(Parla.uiBold(15))
                        .foregroundStyle(Parla.ink)
                    Text(detail)
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                trailing
            }
            if state != .ready {
                Toggle("Download voices over cellular", isOn: $library.allowsCellular)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.ink)
                    .tint(Parla.accent)
            }
        }
        .confirmationDialog("Download \(pack.megabytes) MB over cellular?", isPresented: $askCellular, titleVisibility: .visible) {
            Button("Download now") { library.download(language, cellular: true) }
            Button("Wait for Wi-Fi", role: .cancel) { library.download(language, cellular: false) }
        } message: {
            Text("Your carrier may charge for mobile data.")
        }
    }

    private var detail: String {
        switch state {
        case .ready: return "Downloaded. Works offline."
        case .downloading(let p): return "Downloading · \(Int(p * 100))% of \(pack.megabytes) MB"
        case .installing: return "Almost ready…"
        case .missing: return "Using the iPhone voice. Natural voice is \(pack.megabytes) MB."
        case .waitingForWiFi: return "Waiting for Wi-Fi to download \(pack.megabytes) MB. Using the iPhone voice for now."
        case .failed: return "The download didn't finish. Using the iPhone voice for now."
        }
    }

    @ViewBuilder private var trailing: some View {
        switch state {
        case .ready:
            Button("Remove") { library.remove(pack) }
                .font(Parla.uiBold(14))
                .tint(Parla.accent)
        case .downloading, .installing:
            ProgressView()
        case .missing, .waitingForWiFi, .failed:
            Button(state == .failed ? "Try again" : "Download") {
                if library.isOnWiFi || library.allowsCellular {
                    library.download(language, cellular: false)
                } else {
                    askCellular = true
                }
            }
            .font(Parla.uiBold(14))
            .tint(Parla.accent)
        }
    }
}
