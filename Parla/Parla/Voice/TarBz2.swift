import Foundation

/// Unpacks a `.tar.bz2` voice archive. iOS has libbz2 but no tar, so the tar part is read here.
/// Streams in chunks, so a 130 MB archive never sits in memory at once.
enum TarBz2 {
    enum Failure: LocalizedError {
        case unreadable
        case corrupt
        case write(String)

        var errorDescription: String? {
            switch self {
            case .unreadable: return "The voice download couldn't be opened."
            case .corrupt: return "The voice download was damaged."
            case .write(let path): return "Couldn't save \(path)."
            }
        }
    }

    static func extract(_ archive: URL, into folder: URL) throws {
        guard let input = FileHandle(forReadingAtPath: archive.path) else { throw Failure.unreadable }
        defer { try? input.close() }
        let tar = TarWriter(root: folder)

        var stream = bz_stream()
        guard BZ2_bzDecompressInit(&stream, 0, 0) == BZ_OK else { throw Failure.corrupt }
        defer { BZ2_bzDecompressEnd(&stream) }

        let outSize = 1 << 20
        var out = [CChar](repeating: 0, count: outSize)
        var finished = false
        while !finished {
            guard let chunk = try input.read(upToCount: 1 << 20), !chunk.isEmpty else { break }
            try chunk.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
                stream.next_in = UnsafeMutablePointer(mutating: raw.bindMemory(to: CChar.self).baseAddress)
                stream.avail_in = UInt32(chunk.count)
                while stream.avail_in > 0 && !finished {
                    let status: Int32 = out.withUnsafeMutableBufferPointer { buffer in
                        stream.next_out = buffer.baseAddress
                        stream.avail_out = UInt32(outSize)
                        return BZ2_bzDecompress(&stream)
                    }
                    guard status == BZ_OK || status == BZ_STREAM_END else { throw Failure.corrupt }
                    let produced = outSize - Int(stream.avail_out)
                    if produced > 0 {
                        try out.withUnsafeBytes { try tar.feed(UnsafeRawBufferPointer(rebasing: $0[0..<produced])) }
                    }
                    if status == BZ_STREAM_END { finished = true }
                }
            }
        }
        guard finished else { throw Failure.corrupt }
        try tar.finish()
    }
}

/// Reads tar records as bytes arrive and writes regular files under `root`.
/// Handles ustar prefixes, GNU long names and pax paths, which is what the voice archives use.
private final class TarWriter {
    private let root: URL
    private var header = Data()
    private var pendingName: String?
    private var file: FileHandle?
    private var remaining = 0
    private var padding = 0
    private var collecting: Data?
    private var collectingKind: UInt8 = 0
    private var ended = false

    init(root: URL) {
        self.root = root
    }

    func feed(_ bytes: UnsafeRawBufferPointer) throws {
        var offset = 0
        while offset < bytes.count && !ended {
            if remaining > 0 {
                let take = min(remaining, bytes.count - offset)
                let slice = Data(bytes[offset..<offset + take])
                if collecting != nil {
                    collecting?.append(slice)
                } else {
                    try file?.write(contentsOf: slice)
                }
                remaining -= take
                offset += take
                if remaining == 0 { try closeEntry() }
            } else if padding > 0 {
                let skip = min(padding, bytes.count - offset)
                padding -= skip
                offset += skip
            } else {
                let take = min(512 - header.count, bytes.count - offset)
                header.append(contentsOf: bytes[offset..<offset + take])
                offset += take
                if header.count == 512 {
                    try openEntry(header)
                    header.removeAll(keepingCapacity: true)
                }
            }
        }
    }

    func finish() throws {
        try? file?.close()
        file = nil
    }

    private func openEntry(_ block: Data) throws {
        if block.allSatisfy({ $0 == 0 }) {
            ended = true
            return
        }
        let bytes = [UInt8](block)
        let size = Self.octal(bytes[124..<136])
        let kind = bytes[156]
        var name = Self.string(bytes[0..<100])
        if bytes[257..<262] == [0x75, 0x73, 0x74, 0x61, 0x72] {
            let prefix = Self.string(bytes[345..<500])
            if !prefix.isEmpty { name = prefix + "/" + name }
        }
        if let pendingName {
            name = pendingName
            self.pendingName = nil
        }
        remaining = size
        padding = (512 - size % 512) % 512

        switch kind {
        case UInt8(ascii: "L"), UInt8(ascii: "x"):
            collecting = Data()
            collectingKind = kind
        case UInt8(ascii: "0"), 0:
            let target = try destination(for: name)
            try FileManager.default.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
            guard FileManager.default.createFile(atPath: target.path, contents: nil),
                  let handle = FileHandle(forWritingAtPath: target.path) else {
                throw TarBz2.Failure.write(name)
            }
            file = handle
        case UInt8(ascii: "5"):
            try FileManager.default.createDirectory(at: try destination(for: name), withIntermediateDirectories: true)
        default:
            break
        }
        if remaining == 0 { try closeEntry() }
    }

    private func closeEntry() throws {
        if let data = collecting {
            if collectingKind == UInt8(ascii: "L") {
                pendingName = String(decoding: data.prefix { $0 != 0 }, as: UTF8.self)
            } else {
                pendingName = Self.paxPath(data)
            }
            collecting = nil
        }
        try? file?.close()
        file = nil
    }

    /// Refuses paths that would land outside the voice folder.
    private func destination(for name: String) throws -> URL {
        let parts = name.split(separator: "/").filter { $0 != "." && !$0.isEmpty }
        guard !parts.contains("..") else { throw TarBz2.Failure.corrupt }
        return parts.reduce(root) { $0.appendingPathComponent(String($1)) }
    }

    private static func string(_ bytes: ArraySlice<UInt8>) -> String {
        String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
    }

    private static func octal(_ bytes: ArraySlice<UInt8>) -> Int {
        let text = string(bytes).trimmingCharacters(in: .whitespaces)
        return Int(text, radix: 8) ?? 0
    }

    /// Pax records look like "27 path=some/long/name\n".
    private static func paxPath(_ data: Data) -> String? {
        let text = String(decoding: data, as: UTF8.self)
        for line in text.split(separator: "\n") {
            guard let space = line.firstIndex(of: " ") else { continue }
            let record = line[line.index(after: space)...]
            if record.hasPrefix("path=") { return String(record.dropFirst(5)) }
        }
        return nil
    }
}
