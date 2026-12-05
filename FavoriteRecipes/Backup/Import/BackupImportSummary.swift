import Foundation

/// What restoring a backup did.
struct BackupImportSummary: Equatable {
    var added = 0
    var updated = 0
    var skipped = 0
    /// Recipes added to the shopping list.
    var shoppingRecipesAdded = 0
}
