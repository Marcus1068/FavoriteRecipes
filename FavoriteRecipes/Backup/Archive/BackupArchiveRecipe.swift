import Foundation

/// A recipe found in a backup, with the folder its files are in.
nonisolated struct BackupArchiveRecipe: Equatable, Sendable {
    /// The folder inside the archive, ending in `/`.
    var folder: String
    var recipe: BackupRecipe
}
