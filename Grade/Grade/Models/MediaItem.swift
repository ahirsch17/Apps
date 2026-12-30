import AVFoundation
import CoreImage
import Observation
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

enum MediaKind: String, Codable {
    case photo, video
}

enum BaseChoice: Codable, Hashable {
    case original
    case look(String)
    /// Unsaved "match this photo" look, holding the reference photo's color stats.
    case match(ColorStats)
}

struct EditState: Codable, Hashable {
    var base: BaseChoice = .original
    var strength: Float = 1
    var protectSkin = true
    var tune = LookRecipe.neutral
    var effects = Effects.none
    var shifts: [ColorShift] = []
    var crop = Crop()
    /// Optional so edits saved before it existed still open.
    var scene: SceneEdit?

    var isEdited: Bool {
        scene != nil || base != .original || tune != .neutral || effects != .none || !crop.isIdentity
            || shifts.contains { !$0.params.isNeutral }
    }

    /// The parts of an edit that make sense on another photo from the same shoot.
    /// Drawn areas and crop position are photo-specific; color changes carry over by color, not by location.
    func transferable() -> EditState {
        var copy = self
        copy.shifts = shifts.filter { $0.strokes.isEmpty }.map {
            var shift = $0
            shift.samplePoint = nil
            return shift
        }
        copy.crop = Crop(aspect: crop.aspect)
        copy.scene = nil
        return copy
    }
}

@Observable
final class MediaItem: Identifiable {
    let id = UUID()
    let kind: MediaKind
    /// Local copy of the original file, used for full-quality export.
    let url: URL
    /// Display-size copy (about 1600 px) used for previews and color picking.
    let proxy: CGImage
    let thumbnail: CGImage
    let stats: ColorStats?
    let duration: Double

    var edit = EditState()
    var editedThumbnail: UIImage?

    init(kind: MediaKind, url: URL, proxy: CGImage, thumbnail: CGImage, duration: Double = 0) {
        self.kind = kind
        self.url = url
        self.proxy = proxy
        self.thumbnail = thumbnail
        self.stats = ColorStats.measure(proxy)
        self.duration = duration
    }

    var aspectRatio: CGFloat { CGFloat(proxy.width) / CGFloat(max(proxy.height, 1)) }
    var displayThumbnail: UIImage { editedThumbnail ?? UIImage(cgImage: thumbnail) }

    /// Graded means Auto ran and nothing else was changed. Anything else edited says so.
    var editLabel: String {
        guard edit.isEdited else { return "Not edited" }
        let onlyAuto = edit.scene != nil && edit.base == .original && edit.tune == .neutral
            && edit.effects == .none && edit.crop.isIdentity && edit.shifts.allSatisfy(\.params.isNeutral)
        return onlyAuto ? "Graded" : "Edited"
    }
}

@Observable
@MainActor
final class MediaStore {
    var items: [MediaItem] = []
    var importing = 0
    var progressLabel: String?
    var progress: Double = 0
    /// "Copy edit" clipboard for pasting a look onto other photos from the same shoot.
    var copiedEdit: EditState?

    /// What's written to disk so photos and edits are still here after the app closes.
    private struct Stored: Codable {
        var file: String
        var kind: MediaKind
        var edit: EditState?
    }

    private var restored = false
    private var grading = false

    private var indexURL: URL { MediaImporter.importDirectory.appendingPathComponent("library.json") }

    func save() {
        // A half-loaded library would overwrite the full list.
        guard restored else { return }
        let stored = items.map { Stored(file: $0.url.lastPathComponent, kind: $0.kind, edit: $0.edit.isEdited ? $0.edit : nil) }
        if let data = try? JSONEncoder().encode(stored) {
            try? data.write(to: indexURL, options: .atomic)
        }
    }

    func restore(library: LookLibrary) async {
        guard !restored, items.isEmpty, importing == 0 else { return }
        var stored: [Stored] = []
        if let data = try? Data(contentsOf: indexURL) {
            stored = (try? JSONDecoder().decode([Stored].self, from: data)) ?? []
        }
        importing += stored.count
        for (index, entry) in stored.enumerated() {
            let url = MediaImporter.importDirectory.appendingPathComponent(entry.file)
            let item: MediaItem?
            switch entry.kind {
            case .photo: item = await Task.detached(priority: .userInitiated) { MediaImporter.makePhoto(url: url) }.value
            case .video: item = await MediaImporter.makeVideo(url: url)
            }
            if let item {
                if let edit = entry.edit { item.edit = edit }
                // Anything added while this was loading stays after the saved photos.
                items.insert(item, at: min(index, items.count))
                refreshThumbnail(item, library: library)
            }
            importing -= 1
        }
        restored = true
        save()
    }

    func add(_ picks: [PhotosPickerItem]) async {
        importing += picks.count
        for pick in picks {
            if let item = await MediaImporter.load(pick) {
                items.append(item)
            }
            importing -= 1
        }
        save()
    }

    /// Grades every photo that has no Auto edit yet. Videos stay for a manual edit.
    func gradeUngraded(library: LookLibrary) async {
        guard !grading else { return }
        grading = true
        defer {
            grading = false
            progressLabel = nil
        }
        var done = 0
        var skipped: Set<UUID> = []
        while true {
            let pending = items.filter { $0.kind == .photo && $0.edit.scene == nil && !skipped.contains($0.id) }
            guard !pending.isEmpty else { break }
            let total = done + pending.count
            for item in pending {
                done += 1
                progressLabel = "Grading \(done) of \(total)"
                progress = Double(done - 1) / Double(total)
                let name = item.url.lastPathComponent
                let proxy = item.proxy
                let found = await Task.detached(priority: .userInitiated) { () -> SceneEdit? in
                    let read: SceneRead
                    if let saved = SceneMapStore.shared.scene(for: name) {
                        read = saved
                    } else if let map = SceneReader.read(proxy) {
                        read = SceneRead(map)
                        SceneMapStore.shared.save(read, for: name)
                    } else {
                        return nil
                    }
                    let guess = read.guess
                    return SceneEdit(photo: name, kind: guess.kind, light: guess.light)
                }.value
                if let found, item.edit.scene == nil, items.contains(where: { $0.id == item.id }) {
                    item.edit.scene = found
                    refreshThumbnail(item, library: library)
                } else if found == nil {
                    skipped.insert(item.id)
                }
            }
        }
        save()
    }

    /// The photo from the opening screen, so the app can be tried without picking one.
    @discardableResult
    func addSample() async -> MediaItem? {
        guard let data = UIImage(named: "sample")?.jpegData(compressionQuality: 0.95) else { return nil }
        let url = MediaImporter.newFileURL(extension: "jpg")
        guard (try? data.write(to: url)) != nil,
              let item = await Task.detached(priority: .userInitiated, operation: { MediaImporter.makePhoto(url: url) }).value
        else { return nil }
        items.append(item)
        save()
        return item
    }

    func remove(_ item: MediaItem) {
        items.removeAll { $0.id == item.id }
        try? FileManager.default.removeItem(at: item.url)
        SceneMapStore.shared.remove(item.url.lastPathComponent)
        save()
    }

    func removeAll() {
        for item in items {
            try? FileManager.default.removeItem(at: item.url)
            SceneMapStore.shared.remove(item.url.lastPathComponent)
        }
        items = []
        // Clearing has to stick even if the saved library has not finished loading.
        restored = true
        save()
    }

    func copyEdit(from item: MediaItem) {
        copiedEdit = item.edit.transferable()
    }

    /// Pastes the copied edit, keeping any drawn-area color fixes the target photo already has.
    func paste(_ edit: EditState, onto item: MediaItem, library: LookLibrary) {
        var pasted = edit
        pasted.shifts = item.edit.shifts.filter { !$0.strokes.isEmpty } + edit.shifts
        pasted.scene = item.edit.scene
        item.edit = pasted
        refreshThumbnail(item, library: library)
    }

    func pasteToAll(_ edit: EditState, except source: MediaItem? = nil, library: LookLibrary) {
        for item in items where item.id != source?.id {
            paste(edit, onto: item, library: library)
        }
    }

    func refreshThumbnail(_ item: MediaItem, library: LookLibrary) {
        save()
        guard item.edit.isEdited else {
            item.editedThumbnail = nil
            return
        }
        let spec = library.spec(for: item.edit.base, item: item)
        let thumb = item.thumbnail
        let edit = item.edit
        Task.detached(priority: .utility) {
            let template = JobTemplate.make(edit: edit, spec: spec)
            let input = CIImage(cgImage: thumb)
            let output = template.job(for: input.extent.size).render(input)
            let image = UIImage(rendering: output)
            await MainActor.run {
                if item.edit == edit { item.editedThumbnail = image }
            }
        }
    }

    /// Saves every edited item to Photos. Returns how many saved and how many failed.
    func saveAllEdited(library: LookLibrary) async -> (saved: Int, failed: Int) {
        let edited = items.filter { $0.edit.isEdited }
        guard !edited.isEmpty else { return (0, 0) }
        var saved = 0
        var failed = 0
        for (index, item) in edited.enumerated() {
            progressLabel = "Saving \(index + 1) of \(edited.count)"
            progress = Double(index) / Double(edited.count)
            let edit = item.edit, spec = library.spec(for: edit.base, item: item)
            let template = await Task.detached(priority: .userInitiated) { JobTemplate.make(edit: edit, spec: spec) }.value
            do {
                try await Exporter.save(item: item, template: template) { fraction in
                    Task { @MainActor in
                        self.progress = (Double(index) + fraction) / Double(edited.count)
                    }
                }
                saved += 1
            } catch {
                failed += 1
            }
        }
        progressLabel = nil
        return (saved, failed)
    }
}

enum MediaImporter {
    static let proxySize: CGFloat = 1600
    static let thumbnailSize: CGFloat = 360

    static var importDirectory: URL {
        // Not Caches: iOS empties that when storage runs low, which would take people's edits with it.
        var dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Imports", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? dir.setResourceValues(values)
        }
        return dir
    }

    static func newFileURL(extension ext: String) -> URL {
        importDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension(ext)
    }

    static func load(_ pick: PhotosPickerItem) async -> MediaItem? {
        if pick.supportedContentTypes.contains(where: { $0.conforms(to: .movie) }) {
            guard let movie = try? await pick.loadTransferable(type: Movie.self) else { return nil }
            return await makeVideo(url: movie.url)
        }
        guard let data = try? await pick.loadTransferable(type: Data.self) else { return nil }
        let ext = pick.supportedContentTypes.first?.preferredFilenameExtension ?? "jpg"
        let url = newFileURL(extension: ext)
        do {
            try data.write(to: url)
        } catch {
            return nil
        }
        return await Task.detached(priority: .userInitiated) { MediaImporter.makePhoto(url: url) }.value
    }

    static func makePhoto(url: URL) -> MediaItem? {
        guard let source = CIImage(contentsOf: url, options: [.applyOrientationProperty: true]) else { return nil }
        let oriented = GradePipeline.normalized(source)
        return makeItem(kind: .photo, url: url, frame: oriented)
    }

    static func makeVideo(url: URL) async -> MediaItem? {
        let asset = AVURLAsset(url: url)
        guard let duration = try? await asset.load(.duration) else { return nil }
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: proxySize, height: proxySize)
        let seconds = duration.seconds.isFinite ? duration.seconds : 0
        let time = CMTime(seconds: seconds / 3, preferredTimescale: 600)
        guard let frame = try? await generator.image(at: time).image else { return nil }
        return makeItem(kind: .video, url: url, frame: CIImage(cgImage: frame), duration: seconds)
    }

    private static func makeItem(kind: MediaKind, url: URL, frame: CIImage, duration: Double = 0) -> MediaItem? {
        let proxyImage = GradePipeline.downscale(frame, maxDimension: proxySize)
        guard let proxy = GradePipeline.cgImage(proxyImage),
              let thumb = GradePipeline.cgImage(GradePipeline.downscale(proxyImage, maxDimension: thumbnailSize))
        else { return nil }
        return MediaItem(kind: kind, url: url, proxy: proxy, thumbnail: thumb, duration: duration)
    }
}

struct Movie: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            let ext = received.file.pathExtension.isEmpty ? "mov" : received.file.pathExtension
            let copy = MediaImporter.newFileURL(extension: ext)
            try FileManager.default.copyItem(at: received.file, to: copy)
            return Movie(url: copy)
        }
    }
}
