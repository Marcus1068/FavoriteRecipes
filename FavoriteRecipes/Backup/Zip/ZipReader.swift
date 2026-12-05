import Foundation

/// Reads a ZIP archive. The file is memory-mapped, so only the entries that are read take up memory.
///
/// An archive from elsewhere is untrusted: paths that leave the archive, encrypted or ZIP64 entries,
/// and entries larger than `maximumEntrySize` are refused, and every entry's checksum is verified.
nonisolated final class ZipReader {
    let entries: [ZipEntry]
    private let entriesByPath: [String: ZipEntry]
    private let data: Data
    private let maximumEntrySize: Int

    convenience init(url: URL, maximumEntrySize: Int) throws {
        let data: Data
        do {
            data = try Data(contentsOf: url, options: .alwaysMapped)
        } catch {
            throw CocoaError(.fileReadUnknown)
        }
        try self.init(data: data, maximumEntrySize: maximumEntrySize)
    }

    init(data: Data, maximumEntrySize: Int) throws {
        self.data = data
        self.maximumEntrySize = maximumEntrySize
        entries = try Self.readCentralDirectory(in: data)
        entriesByPath = Dictionary(entries.map { ($0.path, $0) }, uniquingKeysWith: { first, _ in first })
    }

    /// The entry at `path`, if the archive has one.
    func entry(at path: String) -> ZipEntry? {
        entriesByPath[path]
    }

    /// The uncompressed contents of an entry, checked against its checksum.
    func contents(of entry: ZipEntry) throws -> Data {
        guard entry.uncompressedSize <= maximumEntrySize else { throw ZipError.tooLarge }
        let offset = entry.localHeaderOffset
        guard data.littleEndianUInt32(at: offset) == 0x0403_4B50,
              let nameLength = data.littleEndianUInt16(at: offset + 26),
              let extraLength = data.littleEndianUInt16(at: offset + 28) else { throw ZipError.damaged }
        let start = offset + 30 + Int(nameLength) + Int(extraLength)
        guard start + entry.compressedSize <= data.count else { throw ZipError.damaged }
        let body = data[(data.startIndex + start)..<(data.startIndex + start + entry.compressedSize)]

        let contents: Data
        switch entry.method {
        case 0:
            guard entry.compressedSize == entry.uncompressedSize else { throw ZipError.damaged }
            contents = Data(body)
        case 8:
            contents = try Deflate.decompress(Data(body), size: entry.uncompressedSize)
        default:
            throw ZipError.unsupported
        }
        guard CRC32.checksum(contents) == entry.crc else { throw ZipError.damaged }
        return contents
    }

    // MARK: - Central directory

    private static func readCentralDirectory(in data: Data) throws -> [ZipEntry] {
        guard let end = endOfCentralDirectory(in: data),
              let count = data.littleEndianUInt16(at: end + 10),
              let size = data.littleEndianUInt32(at: end + 12),
              let start = data.littleEndianUInt32(at: end + 16) else { throw ZipError.notAZip }
        guard size != UInt32.max, start != UInt32.max, count != UInt16.max else { throw ZipError.unsupported }
        guard Int(start) + Int(size) <= end else { throw ZipError.damaged }

        var entries: [ZipEntry] = []
        var offset = Int(start)
        for _ in 0..<count {
            guard data.littleEndianUInt32(at: offset) == 0x0201_4B50,
                  let flags = data.littleEndianUInt16(at: offset + 8),
                  let method = data.littleEndianUInt16(at: offset + 10),
                  let crc = data.littleEndianUInt32(at: offset + 16),
                  let compressedSize = data.littleEndianUInt32(at: offset + 20),
                  let uncompressedSize = data.littleEndianUInt32(at: offset + 24),
                  let nameLength = data.littleEndianUInt16(at: offset + 28),
                  let extraLength = data.littleEndianUInt16(at: offset + 30),
                  let commentLength = data.littleEndianUInt16(at: offset + 32),
                  let localOffset = data.littleEndianUInt32(at: offset + 42) else { throw ZipError.damaged }
            let nameStart = data.startIndex + offset + 46
            guard nameStart + Int(nameLength) <= data.endIndex else { throw ZipError.damaged }
            if flags & 1 == 1 { throw ZipError.unsupported }
            if compressedSize == UInt32.max || uncompressedSize == UInt32.max || localOffset == UInt32.max {
                throw ZipError.unsupported
            }
            guard let path = String(bytes: data[nameStart..<(nameStart + Int(nameLength))], encoding: .utf8) else {
                throw ZipError.unsupported
            }
            try checkPath(path)
            if !path.hasSuffix("/") {
                entries.append(ZipEntry(path: path, method: method, crc: crc,
                                        compressedSize: Int(compressedSize), uncompressedSize: Int(uncompressedSize),
                                        localHeaderOffset: Int(localOffset)))
            }
            offset += 46 + Int(nameLength) + Int(extraLength) + Int(commentLength)
        }
        return entries
    }

    /// The offset of the end-of-central-directory record, searched from the end because a comment may follow it.
    private static func endOfCentralDirectory(in data: Data) -> Int? {
        guard data.count >= 22 else { return nil }
        let lowest = max(0, data.count - 22 - Int(UInt16.max))
        for offset in stride(from: data.count - 22, through: lowest, by: -1)
        where data.littleEndianUInt32(at: offset) == 0x0605_4B50 {
            return offset
        }
        return nil
    }

    /// Refuses paths that would leave the archive when unpacked.
    private static func checkPath(_ path: String) throws {
        let parts = path.split(separator: "/", omittingEmptySubsequences: false)
        guard !path.hasPrefix("/"), !path.contains("\\"), !path.contains("\0"),
              !parts.contains(where: { $0 == ".." }) else { throw ZipError.unsafePath }
    }
}
