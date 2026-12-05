import Foundation

/// The user's choices for restoring a backup.
struct BackupImportOptions: Equatable {
    var changes: BackupChangePolicy = .keepCurrent
    var includeShoppingList = true
    var includeSettings = false
}
