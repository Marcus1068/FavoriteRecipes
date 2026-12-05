import Foundation

/// Why a ZIP file could not be written or read.
nonisolated enum ZipError: Error, Equatable {
    /// The file is not a ZIP file at all.
    case notAZip
    /// The file uses a feature this reader does not support (encryption, ZIP64, other compression).
    case unsupported
    /// An entry is cut off or its checksum does not match.
    case damaged
    /// An entry, or the whole archive, is larger than allowed.
    case tooLarge
    /// An entry's path points outside the archive, e.g. with `..`.
    case unsafePath
}
