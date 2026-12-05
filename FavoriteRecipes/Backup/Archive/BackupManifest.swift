import Foundation

/// What a backup holds. Read first, to make sure a file really is a backup the app understands.
nonisolated struct BackupManifest: Codable, Equatable, Sendable {
    var format = BackupFormat.formatName
    var version = BackupFormat.currentVersion
    var createdAt: Date
    /// The app version that wrote the backup, for support questions.
    var appVersion: String
    var recipeCount: Int
}
