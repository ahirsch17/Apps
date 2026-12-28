import CryptoKit
import Foundation
import Network

/// One file of a voice pack, pinned to its exact size and SHA-256.
struct VoiceFile {
    let url: URL
    let name: String
    let bytes: Int64
    let sha256: String
}

/// A downloadable set of natural voices. One pack covers every language but Mandarin.
enum VoicePack: String, CaseIterable {
    /// Supertonic 3: five women's and five men's voices, many languages, MIT code and OpenRAIL-M weights.
    case main
    /// Piper "chaowen" (CC0 dataset, fine-tuned from a CC BY 4.0 Hi-Fi TTS base). Supertonic has no Chinese.
    case mandarin

    static func `for`(_ language: Language) -> VoicePack {
        language == .mandarin ? .mandarin : .main
    }

    static let mainArchiveFolder = "sherpa-onnx-supertonic-3-tts-int8-2026-05-11"

    var files: [VoiceFile] {
        switch self {
        case .main:
            return [VoiceFile(
                url: URL(string: "https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/\(Self.mainArchiveFolder).tar.bz2")!,
                name: "main.tar.bz2",
                bytes: 128_774_318,
                sha256: "82fa96f91c4ef8abaae3a14a3f4153facf88bed821d1f7331cec2700f432c427"
            )]
        case .mandarin:
            // Pinned to the retrained model. Older copies with the same name descend from a non-commercial dataset.
            return [
                VoiceFile(
                    url: URL(string: "https://huggingface.co/rhasspy/piper-voices/resolve/cf910fb59f1d79ab3b625a63993a108751c6c25d/zh/zh_CN/chaowen/medium/zh_CN-chaowen-medium.onnx")!,
                    name: "zh_CN-chaowen-medium.onnx",
                    bytes: 63_221_984,
                    sha256: "83a5268616ad0aa2d3e2b67158824b5e23b24e0973473ce28859c059457b824e"
                ),
                VoiceFile(
                    url: URL(string: "https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/lexicon-zh-g2pw.txt")!,
                    name: "lexicon.txt",
                    bytes: 2_064_505,
                    sha256: "003e76f89fec389ec109b557f47cc315a1ac31a99091f0cc9d15949f9024416b"
                )
            ]
        }
    }

    var bytes: Int64 { files.reduce(0) { $0 + $1.bytes } }

    /// Download size, shown before and during the download.
    var megabytes: Int { Int((Double(bytes) / 1_000_000).rounded()) }

    /// Where the unpacked voice lives. Re-downloadable, so it's kept out of iCloud backups.
    var folder: URL {
        VoiceLibrary.root.appendingPathComponent(rawValue, isDirectory: true)
    }

    /// Changes whenever the pinned files change, so an outdated voice is replaced.
    var version: String { files.map(\.sha256).joined(separator: ",") }

    var isInstalled: Bool {
        guard let marker = try? String(contentsOf: folder.appendingPathComponent(".ready"), encoding: .utf8) else { return false }
        return marker == version
    }
}

/// Checks and installs downloaded voice files.
enum VoiceInstaller {
    enum Failure: Error { case damaged, missing }

    /// True when the file has exactly the expected size and SHA-256.
    static func verify(_ file: URL, bytes: Int64, sha256: String) -> Bool {
        guard let handle = try? FileHandle(forReadingFrom: file) else { return false }
        defer { try? handle.close() }
        var hasher = SHA256()
        var total: Int64 = 0
        while true {
            let chunk: Data
            do {
                guard let next = try handle.read(upToCount: 1 << 20), !next.isEmpty else { break }
                chunk = next
            } catch {
                return false
            }
            total += Int64(chunk.count)
            if total > bytes { return false }
            hasher.update(data: chunk)
        }
        guard total == bytes else { return false }
        let digest = hasher.finalize().map { String(format: "%02x", $0) }.joined()
        return digest == sha256
    }

    /// Builds the pack in a scratch folder, then swaps it in, so a half-written voice is never used.
    static func install(_ pack: VoicePack, downloads: [URL]) throws {
        let fm = FileManager.default
        let root = VoiceLibrary.root
        let scratch = root.appendingPathComponent("\(pack.rawValue).partial", isDirectory: true)
        defer { try? fm.removeItem(at: scratch) }
        try? fm.removeItem(at: scratch)
        try fm.createDirectory(at: scratch, withIntermediateDirectories: true)

        let built: URL
        switch pack {
        case .main:
            try TarBz2.extract(downloads[0], into: scratch)
            built = scratch.appendingPathComponent(VoicePack.mainArchiveFolder, isDirectory: true)
            guard fm.fileExists(atPath: built.appendingPathComponent("tts.json").path) else { throw Failure.missing }
        case .mandarin:
            built = scratch.appendingPathComponent("mandarin", isDirectory: true)
            try fm.createDirectory(at: built, withIntermediateDirectories: true)
            for (file, download) in zip(pack.files, downloads) {
                try fm.moveItem(at: download, to: built.appendingPathComponent(file.name))
            }
            let model = try FileHandle(forWritingTo: built.appendingPathComponent(pack.files[0].name))
            defer { try? model.close() }
            try model.seekToEnd()
            try model.write(contentsOf: mandarinMetadata)
            try Data(mandarinTokens.utf8).write(to: built.appendingPathComponent("tokens.txt"))
        }

        try Data(pack.version.utf8).write(to: built.appendingPathComponent(".ready"))
        try? fm.removeItem(at: pack.folder)
        try fm.moveItem(at: built, to: pack.folder)
        var voices = root
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? voices.setResourceValues(values)
    }

    /// The model description sherpa-onnx reads, encoded as ONNX `metadata_props` (field 14) to append to the model.
    static var mandarinMetadata: Data {
        let pairs = [
            ("model_type", "vits"), ("comment", "piper"), ("language", "Chinese"), ("voice", "zh"),
            ("version", "1"), ("has_espeak", "0"), ("has_g2pw", "1"), ("n_speakers", "1"), ("sample_rate", "22050")
        ]
        var data = Data()
        for (key, value) in pairs {
            let k = Array(key.utf8), v = Array(value.utf8)
            let entry = [0x0a, UInt8(k.count)] + k + [0x12, UInt8(v.count)] + v
            data.append(contentsOf: [0x72, UInt8(entry.count)] + entry)
        }
        return data
    }

    /// The pinyin symbols the chaowen model was trained on, in id order.
    static var mandarinTokens: String {
        let symbols = "_ ^ $ Ø b p m f d t n l g k h j q x zh ch sh r z c s y w a o e ai ei ao ou an en ang eng ong i ia ie iao iu ian in iang ing iong u ua uo uai ui uan un uang ueng v ve van vn er ue 1 2 3 4 5"
            .split(separator: " ").map(String.init)
        var lines = symbols.enumerated().map { "\($1) \($0)" }
        let punctuation: [(Int, [String])] = [
            (69, ["。", "."]), (70, ["？", "?"]), (71, ["！", "!"]),
            (72, ["—", "…", "、", "，", ",", "：", ":", "；", ";", " "])
        ]
        for (id, marks) in punctuation { lines += marks.map { "\($0) \(id)" } }
        return lines.joined(separator: "\n") + "\n"
    }
}

/// Downloads and installs voice packs. By default this only happens on Wi-Fi.
/// Until a pack is ready, speech falls back to the iPhone's built-in voice.
@MainActor
final class VoiceLibrary: NSObject, ObservableObject {
    static let shared = VoiceLibrary()

    enum State: Equatable {
        case missing
        case waitingForWiFi
        case downloading(Double)
        case installing
        case ready
        case failed
    }

    @Published private(set) var states: [VoicePack: State] = [:]
    /// Off by default. When on, voices may download over cellular data.
    @Published var allowsCellular: Bool {
        didSet {
            UserDefaults.standard.set(allowsCellular, forKey: Self.cellularKey)
            if allowsCellular {
                for (pack, state) in states where state == .waitingForWiFi { start(pack, cellular: true) }
            }
        }
    }

    private static let cellularKey = "voice.cellular"
    private static let removedKey = "voice.removed"

    nonisolated static var root: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Voices", isDirectory: true)
    }

    private struct Job {
        let pack: VoicePack
        let cellular: Bool
        var index = 0
        var downloads: [URL] = []
        var task: URLSessionDownloadTask?
    }

    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 60
        config.timeoutIntervalForResource = 60 * 30
        return URLSession(configuration: config, delegate: self, delegateQueue: .main)
    }()
    private var jobs: [Int: Job] = [:]
    private var generation = 0
    private let monitor = NWPathMonitor()
    private var onWiFi: Bool?

    private override init() {
        allowsCellular = UserDefaults.standard.bool(forKey: Self.cellularKey)
        super.init()
        for pack in VoicePack.allCases {
            if pack.isInstalled {
                states[pack] = .ready
            } else {
                try? FileManager.default.removeItem(at: pack.folder)
                states[pack] = .missing
            }
        }
        monitor.pathUpdateHandler = { path in
            let wifi = path.status == .satisfied && !path.isExpensive && !path.isConstrained
                && (path.usesInterfaceType(.wifi) || path.usesInterfaceType(.wiredEthernet))
            Task { @MainActor in VoiceLibrary.shared.networkChanged(wifi: wifi) }
        }
        monitor.start(queue: DispatchQueue(label: "parla.voice.network"))
    }

    private func networkChanged(wifi: Bool) {
        onWiFi = wifi
        guard wifi else { return }
        for (pack, state) in states where state == .waitingForWiFi { start(pack, cellular: false) }
    }

    private nonisolated static func preload(_ pack: VoicePack) {
        Task.detached(priority: .utility) { await NeuralVoiceEngine.shared.preload(pack) }
    }

    func state(for language: Language) -> State {
        states[VoicePack.for(language)] ?? .missing
    }

    private var removed: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: Self.removedKey) ?? []) }
        set { UserDefaults.standard.set(Array(newValue), forKey: Self.removedKey) }
    }

    /// Gets this language's voice ready if the network allows. Safe to call often.
    /// A failed download waits for the learner to try again.
    func prepare(_ language: Language) {
        #if DEBUG
        if DebugLaunch.skipsVoiceDownload { return }
        #endif
        let pack = VoicePack.for(language)
        switch states[pack] ?? .missing {
        case .missing:
            guard !removed.contains(pack.rawValue) else { return }
            if allowsCellular || onWiFi == true {
                start(pack, cellular: allowsCellular)
            } else {
                states[pack] = .waitingForWiFi
            }
        case .ready:
            Self.preload(pack)
        case .waitingForWiFi, .downloading, .installing, .failed:
            break
        }
    }

    /// The learner asked for the download. `cellular` allows mobile data for this one download.
    func download(_ language: Language, cellular: Bool) {
        let pack = VoicePack.for(language)
        removed.remove(pack.rawValue)
        switch states[pack] ?? .missing {
        case .missing, .failed, .waitingForWiFi:
            if cellular || allowsCellular || onWiFi == true {
                start(pack, cellular: cellular || allowsCellular)
            } else {
                states[pack] = .waitingForWiFi
            }
        default:
            break
        }
    }

    var isOnWiFi: Bool { onWiFi == true }

    /// Frees the space and stays on the iPhone voice until the learner downloads it again.
    func remove(_ pack: VoicePack) {
        Task { await NeuralVoiceEngine.shared.unload(pack) }
        try? FileManager.default.removeItem(at: pack.folder)
        removed.insert(pack.rawValue)
        states[pack] = .missing
    }

    /// Stops every download and deletes every voice.
    func eraseAll() {
        generation += 1
        for job in jobs.values {
            job.task?.cancel()
            job.downloads.forEach { try? FileManager.default.removeItem(at: $0) }
        }
        jobs.removeAll()
        for pack in VoicePack.allCases {
            Task { await NeuralVoiceEngine.shared.unload(pack) }
            states[pack] = .missing
        }
        try? FileManager.default.removeItem(at: Self.root)
        allowsCellular = false
        UserDefaults.standard.removeObject(forKey: Self.cellularKey)
    }

    private func start(_ pack: VoicePack, cellular: Bool) {
        states[pack] = .downloading(0)
        fetch(Job(pack: pack, cellular: cellular))
    }

    private func fetch(_ job: Job) {
        var job = job
        var request = URLRequest(url: job.pack.files[job.index].url)
        request.allowsCellularAccess = job.cellular
        request.allowsExpensiveNetworkAccess = job.cellular
        request.allowsConstrainedNetworkAccess = job.cellular
        let task = session.downloadTask(with: request)
        job.task = task
        jobs[task.taskIdentifier] = job
        task.resume()
    }

    private func fail(_ job: Job, waiting: Bool = false) {
        job.downloads.forEach { try? FileManager.default.removeItem(at: $0) }
        states[job.pack] = waiting ? .waitingForWiFi : .failed
    }

    private func received(_ job: Job, file: URL) {
        var job = job
        job.downloads.append(file)
        if job.index + 1 < job.pack.files.count {
            job.index += 1
            fetch(job)
            return
        }
        let pack = job.pack
        let downloads = job.downloads
        let started = generation
        states[pack] = .installing
        Task.detached(priority: .utility) {
            var ok = zip(pack.files, downloads).allSatisfy { VoiceInstaller.verify($1, bytes: $0.bytes, sha256: $0.sha256) }
            if ok {
                do { try VoiceInstaller.install(pack, downloads: downloads) } catch { ok = false }
            }
            downloads.forEach { try? FileManager.default.removeItem(at: $0) }
            let installed = ok
            await MainActor.run {
                let library = VoiceLibrary.shared
                guard library.generation == started else {
                    try? FileManager.default.removeItem(at: pack.folder)
                    return
                }
                library.states[pack] = installed ? .ready : .failed
                if installed { Self.preload(pack) }
            }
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
            guard let job = jobs[id] else { return }
            let before = job.pack.files.prefix(job.index).reduce(Int64(0)) { $0 + $1.bytes }
            let fraction = Double(before + totalBytesWritten) / Double(job.pack.bytes)
            states[job.pack] = .downloading(min(fraction, 1))
        }
    }

    nonisolated func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        // The system deletes `location` when this returns, so move it first.
        let kept = FileManager.default.temporaryDirectory.appendingPathComponent("voice-\(UUID().uuidString)")
        let moved = (try? FileManager.default.moveItem(at: location, to: kept)) != nil
        let status = (downloadTask.response as? HTTPURLResponse)?.statusCode ?? 0
        let id = downloadTask.taskIdentifier
        MainActor.assumeIsolated {
            guard let job = jobs.removeValue(forKey: id) else {
                try? FileManager.default.removeItem(at: kept)
                return
            }
            if moved && (200...299).contains(status) {
                received(job, file: kept)
            } else {
                try? FileManager.default.removeItem(at: kept)
                fail(job)
            }
        }
    }

    nonisolated func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let error else { return }
        let id = task.taskIdentifier
        let reason = (error as? URLError)?.networkUnavailableReason
        MainActor.assumeIsolated {
            guard let job = jobs.removeValue(forKey: id) else { return }
            // Wi-Fi went away mid-download: wait for it to come back.
            fail(job, waiting: reason != nil && !job.cellular)
        }
    }
}
