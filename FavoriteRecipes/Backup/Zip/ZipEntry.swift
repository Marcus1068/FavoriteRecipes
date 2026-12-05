import Foundation

/// One file in a ZIP archive, as listed in its central directory.
nonisolated struct ZipEntry: Equatable, Sendable {
    /// The path inside the archive, always with `/` as separator.
    var path: String
    /// 0 = stored, 8 = deflated.
    var method: UInt16
    var crc: UInt32
    var compressedSize: Int
    var uncompressedSize: Int
    var localHeaderOffset: Int
}
