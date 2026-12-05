import Foundation

/// A recipe as stored in `recipe.json`: every value, unlike a shared `.favoriterecipe` file,
/// so a restored recipe keeps its identity, favorite, rating and cooking history.
nonisolated struct BackupRecipe: Codable, Equatable, Sendable {
    /// One time the recipe was cooked.
    struct CookEntry: Codable, Equatable, Sendable {
        var id: UUID
        var date: Date
        var note: String?
    }

    var id: UUID
    var name: String
    var category: String
    var createdAt: Date
    var isFavorite: Bool
    var rating: Int
    var tags: [String]
    var ingredientsType: String
    var ingredientsText: String?
    var instructions: String?
    var notes: String?
    var sourceURLString: String?
    var servings: Int?
    var prepMinutes: Int?
    var cookMinutes: Int?
    var cookHistory: [CookEntry]
    /// File names next to `recipe.json`; `nil` when the recipe has no such file.
    var photoFile: String?
    var ingredientsImageFile: String?
    var ingredientsPDFFile: String?

    /// Whether both describe the same recipe in every value. File names don't count, and times may
    /// differ by under a second because the backup stores whole seconds.
    func hasSameValues(as other: BackupRecipe) -> Bool {
        var mine = self
        var theirs = other
        for file in [\BackupRecipe.photoFile, \.ingredientsImageFile, \.ingredientsPDFFile] {
            mine[keyPath: file] = nil
            theirs[keyPath: file] = nil
        }
        guard abs(mine.createdAt.timeIntervalSince(theirs.createdAt)) < 1,
              mine.cookHistory.count == theirs.cookHistory.count,
              zip(mine.cookHistory, theirs.cookHistory).allSatisfy({ entry, other in
                  entry.id == other.id && entry.note == other.note && abs(entry.date.timeIntervalSince(other.date)) < 1
              }) else { return false }
        theirs.createdAt = mine.createdAt
        theirs.cookHistory = mine.cookHistory
        return mine == theirs
    }

    /// Identifies a recipe by what it says rather than by its id, to find a recipe that was added
    /// twice, e.g. once from a shared file. Ignores case, accents and spacing.
    var contentKey: String {
        [name, ingredientsText ?? "", instructions ?? ""].map(Self.normalized).joined(separator: "\u{1F}")
    }

    /// The name, compared without case, accents or extra spaces.
    var nameKey: String { Self.normalized(name) }

    static func normalized(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
