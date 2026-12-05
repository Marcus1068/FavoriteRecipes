import Foundation

/// Names and limits of the backup ZIP file.
///
/// ```
/// manifest.json             what the backup holds and which app wrote it
/// recipes/<id>/recipe.json  one recipe with everything except its files
/// recipes/<id>/photo.jpg    the recipe photo, ingredients photo or PDF, if there are any
/// shopping-list.json        the shopping list
/// settings.json             the app's settings
/// ```
nonisolated enum BackupFormat {
    static let formatName = "FavoriteRecipesBackup"
    static let currentVersion = 1

    static let manifestFile = "manifest.json"
    static let recipesFolder = "recipes/"
    static let recipeFile = "recipe.json"
    static let shoppingListFile = "shopping-list.json"
    static let settingsFile = "settings.json"

    /// No single photo or PDF in a backup may be larger than this.
    static let maximumEntrySize = 200 * 1_024 * 1_024

    static func encoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    static func decoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    /// A file name ending that matches the image's format, so the photos open in other apps too.
    static func imageExtension(for data: Data) -> String {
        let bytes = [UInt8](data.prefix(12))
        if bytes.starts(with: [0xFF, 0xD8]) { return "jpg" }
        if bytes.starts(with: [0x89, 0x50, 0x4E, 0x47]) { return "png" }
        if bytes.count >= 12, bytes[4...7].elementsEqual(Array("ftyp".utf8)) { return "heic" }
        return "img"
    }

    /// The suggested name of a backup file, e.g. "FavoriteRecipes-Backup-2026-12-05.zip".
    static func fileName(for date: Date) -> String {
        "FavoriteRecipes-Backup-\(date.formatted(.iso8601.year().month().day())).zip"
    }
}
