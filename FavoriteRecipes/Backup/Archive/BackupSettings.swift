import Foundation

/// The settings a backup keeps. Only values the user chose; nothing about this device.
nonisolated struct BackupSettings: Codable, Equatable, Sendable {
    var unitSystem: String?
    var recipeSort: String?
    var inspireMeIncludesFavorites: Bool?

    private static let unitSystemKey = "unitSystem"
    private static let recipeSortKey = "recipeSort"
    private static let inspireMeKey = "inspireMeIncludesFavorites"

    init(unitSystem: String? = nil, recipeSort: String? = nil, inspireMeIncludesFavorites: Bool? = nil) {
        self.unitSystem = unitSystem
        self.recipeSort = recipeSort
        self.inspireMeIncludesFavorites = inspireMeIncludesFavorites
    }

    init(defaults: UserDefaults) {
        unitSystem = defaults.string(forKey: Self.unitSystemKey)
        recipeSort = defaults.string(forKey: Self.recipeSortKey)
        inspireMeIncludesFavorites = defaults.object(forKey: Self.inspireMeKey) as? Bool
    }

    /// Writes the settings the backup has. Values the backup doesn't have stay as they are.
    func apply(to defaults: UserDefaults) {
        if let unitSystem { defaults.set(unitSystem, forKey: Self.unitSystemKey) }
        if let recipeSort { defaults.set(recipeSort, forKey: Self.recipeSortKey) }
        if let inspireMeIncludesFavorites { defaults.set(inspireMeIncludesFavorites, forKey: Self.inspireMeKey) }
    }
}
