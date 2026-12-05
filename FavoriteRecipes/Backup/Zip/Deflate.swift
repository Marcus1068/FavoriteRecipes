import Compression
import Foundation

/// Raw DEFLATE (RFC 1951), the compression ZIP files use, through Apple's Compression framework.
nonisolated enum Deflate {
    /// The compressed data, or `nil` when compressing would not make it smaller.
    static func compress(_ data: Data) -> Data? {
        guard !data.isEmpty else { return nil }
        let capacity = data.count
        var output = Data(count: capacity)
        let written = output.withUnsafeMutableBytes { destination in
            data.withUnsafeBytes { source in
                compression_encode_buffer(
                    destination.bindMemory(to: UInt8.self).baseAddress!, capacity,
                    source.bindMemory(to: UInt8.self).baseAddress!, data.count,
                    nil, COMPRESSION_ZLIB
                )
            }
        }
        guard written > 0, written < data.count else { return nil }
        return output.prefix(written)
    }

    /// Decompresses data that must come out exactly `size` bytes long. Never produces more than
    /// `size` bytes, so a manipulated entry cannot inflate beyond what its header announced.
    static func decompress(_ data: Data, size: Int) throws -> Data {
        guard size > 0 else { return Data() }
        guard !data.isEmpty else { throw ZipError.damaged }
        var output = Data(count: size)
        let written = output.withUnsafeMutableBytes { destination in
            data.withUnsafeBytes { source in
                compression_decode_buffer(
                    destination.bindMemory(to: UInt8.self).baseAddress!, size,
                    source.bindMemory(to: UInt8.self).baseAddress!, data.count,
                    nil, COMPRESSION_ZLIB
                )
            }
        }
        guard written == size else { throw ZipError.damaged }
        return output
    }
}
