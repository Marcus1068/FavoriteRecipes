import Foundation

/// Why a backup could not be created or restored, in terms the user can act on.
nonisolated enum BackupError: Error, Equatable {
    /// The file could not be opened at all.
    case unreadable
    /// The file is not a backup of this app.
    case notABackup
    /// The backup comes from a newer app version.
    case newerVersion
    /// Parts of the backup are missing or damaged.
    case damaged
    /// The backup, or a file in it, is too large.
    case tooLarge
    /// The backup file could not be written, e.g. because the device is full.
    case writeFailed

    init(_ error: Error) {
        switch error {
        case let error as BackupError: self = error
        case ZipError.notAZip: self = .notABackup
        case ZipError.tooLarge: self = .tooLarge
        case is ZipError: self = .damaged
        case is DecodingError: self = .damaged
        default: self = .unreadable
        }
    }

    var message: LocalizedStringResource {
        switch self {
        case .unreadable: .backupErrorUnreadable
        case .notABackup: .backupErrorNotABackup
        case .newerVersion: .backupErrorNewerVersion
        case .damaged: .backupErrorDamaged
        case .tooLarge: .backupErrorTooLarge
        case .writeFailed: .backupErrorWriteFailed
        }
    }
}
