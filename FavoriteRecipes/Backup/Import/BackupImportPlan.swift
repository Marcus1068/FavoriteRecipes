import Foundation

/// What restoring a backup would do, worked out before anything changes so the user can decide.
struct BackupImportPlan: Identifiable {
    /// What happens to one recipe of the backup.
    enum Outcome: Equatable {
        /// Not in the app yet; it is added.
        case new
        /// Not in the app, but a recipe with the same name is; it is added and listed for checking.
        case similarName
        /// Already in the app exactly like this; it is skipped.
        case identical
        /// In the app under another id with the same text and photos, e.g. from a shared file; it is skipped.
        case sameContent
        /// In the app, but changed since the backup; the user decides.
        case changed
    }

    struct Item {
        var recipe: BackupArchiveRecipe
        var outcome: Outcome
    }

    let id = UUID()
    var manifest: BackupManifest
    var items: [Item]
    var hasShoppingList: Bool
    var hasSettings: Bool

    func count(_ outcomes: Outcome...) -> Int {
        items.count { outcomes.contains($0.outcome) }
    }

    /// The names of the recipes with this outcome, sorted for display.
    func names(_ outcome: Outcome) -> [String] {
        items.filter { $0.outcome == outcome }
            .map(\.recipe.recipe.name)
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    /// Whether restoring would change anything with these options.
    func hasWork(with options: BackupImportOptions) -> Bool {
        count(.new, .similarName) > 0
            || (count(.changed) > 0 && options.changes != .keepCurrent)
            || (hasShoppingList && options.includeShoppingList)
            || (hasSettings && options.includeSettings)
    }
}
