import Foundation

/// A downloadable set of natural voices. One pack covers every language but Mandarin.
enum VoicePack: String, CaseIterable {
    /// Supertonic 3: five women's and five men's voices, many languages, MIT code and OpenRAIL-M weights.
    case main
    /// Piper "chaowen", CC0. Supertonic has no Chinese.
    case mandarin

    static func `for`(_ language: Language) -> VoicePack {
        language == .mandarin ? .mandarin : .main
    }

    var archiveURL: URL {
        switch self {
        case .main:
            return URL(string: "https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/sherpa-onnx-supertonic-3-tts-int8-2026-05-11.tar.bz2")!
        case .mandarin:
            return URL(string: "https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-zh_CN-chaowen-medium.tar.bz2")!
        }
    }

    /// Top folder inside the archive.
    var archiveFolder: String {
        switch self {
        case .main: return "sherpa-onnx-supertonic-3-tts-int8-2026-05-11"
        case .mandarin: return "vits-piper-zh_CN-chaowen-medium"
        }
    }

    /// Download size, shown before and during the download.
    var megabytes: Int {
        switch self {
        case .main: return 129
        case .mandarin: return 60
        }
    }

    /// Where the unpacked voice lives. Re-downloadable, so it's kept out of iCloud backups.
    var folder: URL {
        VoiceLibrary.root.appendingPathComponent(rawValue, isDirectory: true)
    }

    var isInstalled: Bool {
        FileManager.default.fileExists(atPath: folder.appendingPathComponent(".ready").path)
    }
}

/// Downloads and installs voice packs in the background, so lessons get a natural voice with no setup.
/// Until a pack is ready, speech falls back to the iPhone's built-in voice.
@MainActor
final class VoiceLibrary: NSObject, ObservableObject {
    static let shared = VoiceLibrary()

    enum State: Equatable {
        case missing
        case downloading(Double)
        case installing
        case ready
        case failed
    }

    @Published private(set) var states: [VoicePack: State] = [:]

    nonisolated static var root: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Voices", isDirectory: true)
    }

    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.waitsForConnectivity = true
        config.timeoutIntervalForResource = 60 * 30
        return URLSession(configuration: config, delegate: self, delegateQueue: .main)
    }()
    private var tasks: [Int: VoicePack] = [:]

    private override init() {
        super.init()
        for pack in VoicePack.allCases {
            states[pack] = pack.isInstalled ? .ready : .missing
        }
    }

    private nonisolated static func preload(_ pack: VoicePack) {
        Task.detached(priority: .utility) { await NeuralVoiceEngine.shared.preload(pack) }
    }

    func state(for language: Language) -> State {
        states[VoicePack.for(language)] ?? .missing
    }

    /// Starts the download for this language's voice if it isn't on the phone yet. Safe to call often.
    func prepare(_ language: Language) {
        let pack = VoicePack.for(language)
        switch states[pack] ?? .missing {
        case .missing, .failed:
            start(pack)
        case .ready:
            Self.preload(pack)
        case .downloading, .installing:
            break
        }
    }

    /// Frees the space. The voice downloads again the next time it's needed.
    func remove(_ pack: VoicePack) {
        Task { await NeuralVoiceEngine.shared.unload(pack) }
        try? FileManager.default.removeItem(at: pack.folder)
        states[pack] = .missing
    }

    private func start(_ pack: VoicePack) {
        states[pack] = .downloading(0)
        let task = session.downloadTask(with: pack.archiveURL)
        tasks[task.taskIdentifier] = pack
        task.resume()
    }

    private func install(_ pack: VoicePack, archive: URL) {
        states[pack] = .installing
        Task.detached(priority: .utility) {
            let ok = Self.unpack(pack, archive: archive)
            try? FileManager.default.removeItem(at: archive)
            await MainActor.run {
                VoiceLibrary.shared.states[pack] = ok ? .ready : .failed
            }
            if ok { Self.preload(pack) }
        }
    }

    /// Unpacks to a scratch folder, then swaps it in, so a half-written voice is never used.
    private nonisolated static func unpack(_ pack: VoicePack, archive: URL) -> Bool {
        let fm = FileManager.default
        let scratch = root.appendingPathComponent("\(pack.rawValue).partial", isDirectory: true)
        do {
            try? fm.removeItem(at: scratch)
            try fm.createDirectory(at: scratch, withIntermediateDirectories: true)
            try TarBz2.extract(archive, into: scratch)
            let unpacked = scratch.appendingPathComponent(pack.archiveFolder, isDirectory: true)
            guard fm.fileExists(atPath: unpacked.path) else { return false }
            try? fm.removeItem(at: pack.folder)
            try fm.moveItem(at: unpacked, to: pack.folder)
            try? fm.removeItem(at: scratch)
            var voices = root
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? voices.setResourceValues(values)
            fm.createFile(atPath: pack.folder.appendingPathComponent(".ready").path, contents: Data())
            return true
        } catch {
            try? fm.removeItem(at: scratch)
            return false
        }
    }
}

extension VoiceLibrary: URLSessionDownloadDelegate {
    nonisolated func urlSession(
        _ session: URLSession,
        downloadTask: URLSessionDownloadTask,
        didWriteData bytesWritten: Int64,
        totalBytesWritten: Int64,
        totalBytesExpectedToWrite: Int64
    ) {
        let id = downloadTask.taskIdentifier
        MainActor.assumeIsolated {
            guard let pack = tasks[id] else { return }
            let expected = totalBytesExpectedToWrite > 0 ? Double(totalBytesExpectedToWrite) : Double(pack.megabytes) * 1_000_000
            states[pack] = .downloading(min(Double(totalBytesWritten) / expected, 1))
        }
    }

    nonisolated func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        // The system deletes `location` when this returns, so move it first.
        let kept = FileManager.default.temporaryDirectory.appendingPathComponent("voice-\(UUID().uuidString).tar.bz2")
        let moved = (try? FileManager.default.moveItem(at: location, to: kept)) != nil
        let status = (downloadTask.response as? HTTPURLResponse)?.statusCode ?? 200
        let id = downloadTask.taskIdentifier
        MainActor.assumeIsolated {
            guard let pack = tasks.removeValue(forKey: id) else { return }
            if moved && (200...299).contains(status) {
                install(pack, archive: kept)
            } else {
                try? FileManager.default.removeItem(at: kept)
                states[pack] = .failed
            }
        }
    }

    nonisolated func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard error != nil else { return }
        let id = task.taskIdentifier
        MainActor.assumeIsolated {
            guard let pack = tasks.removeValue(forKey: id) else { return }
            states[pack] = .failed
        }
    }
}
