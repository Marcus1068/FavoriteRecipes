import Foundation

/// Writes a ZIP archive entry by entry straight to a file, so large photos never pile up in memory.
///
/// Supports what backups need: stored and deflated entries with UTF-8 names. Archives larger than
/// 4 GB (ZIP64) are refused.
nonisolated final class ZipWriter {
    private let handle: FileHandle
    private var offset = 0
    private var centralDirectory = Data()
    private var entryCount = 0
    private let time: UInt16
    private let date: UInt16
    private var isFinished = false

    /// Flag bit 11: the entry name is UTF-8.
    private static let utf8Flag: UInt16 = 0x0800
    private static let versionNeeded: UInt16 = 20
    private static let maximumSize = Int(UInt32.max) - 1

    /// Creates (or replaces) the file at `url`.
    init(url: URL, date: Date = .now) throws {
        guard FileManager.default.createFile(atPath: url.path(percentEncoded: false), contents: nil) else {
            throw CocoaError(.fileWriteUnknown)
        }
        handle = try FileHandle(forWritingTo: url)
        (time, self.date) = Self.dosDateTime(date)
    }

    deinit {
        try? handle.close()
    }

    /// Adds a file. `compress` deflates it when that makes it smaller; photos are better stored as they are.
    func add(path: String, data: Data, compress: Bool) throws {
        precondition(!isFinished, "The archive is already finished.")
        let name = Data(path.utf8)
        let compressed = compress ? Deflate.compress(data) : nil
        let body = compressed ?? data
        let method: UInt16 = compressed == nil ? 0 : 8
        let crc = CRC32.checksum(data)
        guard offset + 30 + name.count + body.count < Self.maximumSize,
              data.count < Self.maximumSize, entryCount < Int(UInt16.max) else { throw ZipError.tooLarge }

        var header = Data()
        header.appendLittleEndian(UInt32(0x0403_4B50))
        header.appendLittleEndian(Self.versionNeeded)
        header.appendLittleEndian(Self.utf8Flag)
        header.appendLittleEndian(method)
        header.appendLittleEndian(time)
        header.appendLittleEndian(date)
        header.appendLittleEndian(crc)
        header.appendLittleEndian(UInt32(body.count))
        header.appendLittleEndian(UInt32(data.count))
        header.appendLittleEndian(UInt16(name.count))
        header.appendLittleEndian(UInt16(0))
        header.append(name)

        var central = Data()
        central.appendLittleEndian(UInt32(0x0201_4B50))
        central.appendLittleEndian(Self.versionNeeded)
        central.appendLittleEndian(Self.versionNeeded)
        central.appendLittleEndian(Self.utf8Flag)
        central.appendLittleEndian(method)
        central.appendLittleEndian(time)
        central.appendLittleEndian(date)
        central.appendLittleEndian(crc)
        central.appendLittleEndian(UInt32(body.count))
        central.appendLittleEndian(UInt32(data.count))
        central.appendLittleEndian(UInt16(name.count))
        central.appendLittleEndian(UInt16(0))   // extra field
        central.appendLittleEndian(UInt16(0))   // comment
        central.appendLittleEndian(UInt16(0))   // disk number
        central.appendLittleEndian(UInt16(0))   // internal attributes
        central.appendLittleEndian(UInt32(0))   // external attributes
        central.appendLittleEndian(UInt32(offset))
        central.append(name)

        try handle.write(contentsOf: header)
        try handle.write(contentsOf: body)
        offset += header.count + body.count
        centralDirectory.append(central)
        entryCount += 1
    }

    /// Writes the central directory and closes the file.
    func finish() throws {
        guard !isFinished else { return }
        guard offset + centralDirectory.count < Self.maximumSize else { throw ZipError.tooLarge }
        var end = Data()
        end.appendLittleEndian(UInt32(0x0605_4B50))
        end.appendLittleEndian(UInt16(0))
        end.appendLittleEndian(UInt16(0))
        end.appendLittleEndian(UInt16(entryCount))
        end.appendLittleEndian(UInt16(entryCount))
        end.appendLittleEndian(UInt32(centralDirectory.count))
        end.appendLittleEndian(UInt32(offset))
        end.appendLittleEndian(UInt16(0))
        try handle.write(contentsOf: centralDirectory)
        try handle.write(contentsOf: end)
        try handle.close()
        isFinished = true
    }

    /// The MS-DOS time and date ZIP headers use, in the local time zone.
    private static func dosDateTime(_ date: Date) -> (time: UInt16, date: UInt16) {
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let year = max(1980, min(2107, parts.year ?? 1980))
        let time = (parts.hour ?? 0) << 11 | (parts.minute ?? 0) << 5 | (parts.second ?? 0) / 2
        let day = (year - 1980) << 9 | (parts.month ?? 1) << 5 | (parts.day ?? 1)
        return (UInt16(time), UInt16(day))
    }
}
