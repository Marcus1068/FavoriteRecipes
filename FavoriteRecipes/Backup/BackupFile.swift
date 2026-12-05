import CoreTransferable
import UniformTypeIdentifiers

/// A finished backup file, handed to the system's save dialog.
nonisolated struct BackupFile: Transferable, Sendable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .zip) { file in
            SentTransferredFile(file.url)
        }
        .suggestedFileName { $0.url.lastPathComponent }
    }
}
