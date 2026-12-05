import Foundation
import Testing
@testable import FavoriteRecipes

struct ZipArchiveTests {
    /// Made with `zip -X -r cli.zip folder` on macOS: a folder entry, a stored and a deflated file.
    private static let macOSZip = """
        UEsDBAoAAAAAAHmZhV0AAAAAAAAAAAAAAAAHAAAAZm9sZGVyL1BLAwQKAAAAAAB5mYVdwkEkNQMAAAADAAAAEAAAAGZvbGRlci9z\
        aG9ydC50eHRhYmNQSwMEFAAAAAgAeZmFXcDC84IOAAAAQAEAAA8AAABmb2xkZXIvdGV4dC50eHSLKs9MTUrN4YoapcmiAVBLAQIe\
        AwoAAAAAAHmZhV0AAAAAAAAAAAAAAAAHAAAAAAAAAAAAEADtQQAAAABmb2xkZXIvUEsBAh4DCgAAAAAAeZmFXcJBJDUDAAAAAwAA\
        ABAAAAAAAAAAAQAAAKSBJQAAAGZvbGRlci9zaG9ydC50eHRQSwECHgMUAAAACAB5mYVdwMLzgg4AAABAAQAADwAAAAAAAAABAAAA\
        pIFWAAAAZm9sZGVyL3RleHQudHh0UEsFBgAAAAADAAMAsAAAAJEAAAAAAA==
        """

    private func temporaryURL() -> URL {
        URL.temporaryDirectory.appending(path: UUID().uuidString + ".zip")
    }

    private func write(_ files: [(path: String, data: Data)], compress: Set<String> = []) throws -> Data {
        let url = temporaryURL()
        defer { try? FileManager.default.removeItem(at: url) }
        let writer = try ZipWriter(url: url)
        for file in files {
            try writer.add(path: file.path, data: file.data, compress: compress.contains(file.path))
        }
        try writer.finish()
        return try Data(contentsOf: url)
    }

    @Test func checksumMatchesTheStandard() {
        #expect(CRC32.checksum(Data("123456789".utf8)) == 0xCBF4_3926)
        #expect(CRC32.checksum(Data()) == 0)
    }

    @Test func entriesComeBackAsWritten() throws {
        let text = Data(String(repeating: "200 g Mehl\n", count: 300).utf8)
        let photo = Data((0..<5_000).map { UInt8(truncatingIfNeeded: $0 &* 31) })
        let archive = try write([("manifest.json", text), ("recipes/a/photo.jpg", photo), ("empty.txt", Data())],
                                compress: ["manifest.json", "empty.txt"])
        let reader = try ZipReader(data: archive, maximumEntrySize: 1_000_000)

        #expect(reader.entries.map(\.path) == ["manifest.json", "recipes/a/photo.jpg", "empty.txt"])
        let manifest = try #require(reader.entry(at: "manifest.json"))
        #expect(manifest.method == 8)
        #expect(manifest.compressedSize < text.count)
        #expect(try reader.contents(of: manifest) == text)
        #expect(try reader.contents(of: #require(reader.entry(at: "recipes/a/photo.jpg"))) == photo)
        #expect(try reader.contents(of: #require(reader.entry(at: "empty.txt"))).isEmpty)
    }

    @Test func readsArchivesFromOtherPrograms() throws {
        let data = try #require(Data(base64Encoded: Self.macOSZip))
        let reader = try ZipReader(data: data, maximumEntrySize: 1_000_000)
        #expect(reader.entries.map(\.path) == ["folder/short.txt", "folder/text.txt"])
        #expect(try reader.contents(of: #require(reader.entry(at: "folder/short.txt"))) == Data("abc".utf8))
        let text = try reader.contents(of: #require(reader.entry(at: "folder/text.txt")))
        #expect(text == Data(String(repeating: "Zwiebel\n", count: 40).utf8))
    }

    @Test func refusesSomethingElse() {
        #expect(throws: ZipError.notAZip) {
            try ZipReader(data: Data("not a zip file at all, just some text".utf8), maximumEntrySize: 100)
        }
        #expect(throws: ZipError.notAZip) { try ZipReader(data: Data(), maximumEntrySize: 100) }
    }

    @Test func refusesPathsThatLeaveTheArchive() throws {
        for path in ["../evil.txt", "/etc/evil", "a/../../evil", "a\\b"] {
            let archive = try write([(path, Data("x".utf8))])
            #expect(throws: ZipError.unsafePath) { try ZipReader(data: archive, maximumEntrySize: 100) }
        }
    }

    @Test func detectsDamagedEntries() throws {
        var archive = try write([("a.txt", Data("hello world".utf8))])
        // Change one byte of the stored text, right after the 30-byte header and the 5-byte name.
        archive[35] ^= 0xFF
        let reader = try ZipReader(data: archive, maximumEntrySize: 100)
        #expect(throws: ZipError.damaged) { try reader.contents(of: #require(reader.entry(at: "a.txt"))) }
    }

    @Test func refusesEntriesLargerThanAllowed() throws {
        let archive = try write([("big.txt", Data(count: 1_000))], compress: ["big.txt"])
        let reader = try ZipReader(data: archive, maximumEntrySize: 999)
        #expect(throws: ZipError.tooLarge) { try reader.contents(of: #require(reader.entry(at: "big.txt"))) }
    }

    @Test func cutOffArchivesAreRefused() throws {
        let archive = try write([("a.txt", Data(String(repeating: "x", count: 500).utf8))], compress: ["a.txt"])
        let cutOff = archive.prefix(archive.count - 30)
        #expect(throws: (any Error).self) { try ZipReader(data: cutOff, maximumEntrySize: 1_000) }
    }
}
