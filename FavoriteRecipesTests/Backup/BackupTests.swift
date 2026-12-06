import Foundation
import SwiftData
import Testing
@testable import FavoriteRecipes

/// Creating and restoring backups, including how duplicates are recognised.
@MainActor
struct BackupTests: BackupTesting {
    // MARK: - Round trip

    @Test func aRestoredRecipeKeepsEverything() async throws {
        let source = try makeContainer()
        let original = try insertPizza(into: source)
        let url = try await backup(of: source)

        let target = try makeContainer()
        let summary = try await restore(url, into: target)
        #expect(summary == BackupImportSummary(added: 1, updated: 0, skipped: 0))

        let restored = try #require(try recipes(in: target).first)
        #expect(BackupRecipe(restored).hasSameValues(as: BackupRecipe(original)))
        #expect(restored.id == original.id)
        #expect(restored.isFavorite)
        #expect(restored.cookHistory.first?.note == "Mehr Basilikum")
        #expect(restored.recipeImageData == photo)
        #expect(restored.ingredientsPDFData == pdf)
        #expect(restored.ingredientsImageData == nil)
    }

    @Test func theBackupIsReadableWithoutTheApp() async throws {
        let source = try makeContainer()
        let pizza = try insertPizza(into: source)
        let reader = try ZipReader(url: try await backup(of: source), maximumEntrySize: 1_000_000)
        let folder = "recipes/\(pizza.id.uuidString)/"
        #expect(reader.entry(at: "manifest.json") != nil)
        #expect(reader.entry(at: "settings.json") != nil)
        #expect(reader.entry(at: folder + "recipe.json") != nil)
        #expect(try reader.contents(of: #require(reader.entry(at: folder + "photo.jpg"))) == photo)
        #expect(try reader.contents(of: #require(reader.entry(at: folder + "ingredients.pdf"))) == pdf)
    }

    @Test func restoringTwiceAddsNothingTwice() async throws {
        let source = try makeContainer()
        try insertPizza(into: source)
        try insertSoup(into: source)
        let url = try await backup(of: source)

        let target = try makeContainer()
        _ = try await restore(url, into: target)
        let second = try await restore(url, into: target)
        #expect(second == BackupImportSummary(added: 0, updated: 0, skipped: 2))
        #expect(try recipes(in: target).count == 2)

        // Restoring into the collection the backup came from finds everything too.
        let (plan, _) = try await plan(url, into: source)
        #expect(plan.count(.identical) == 2)
    }

    /// "Delete all recipes" leaves saving to autosave; a restore right after must still add them back.
    @Test func recipesDeletedButNotYetSavedAreRestored() async throws {
        let container = try makeContainer()
        try insertPizza(into: container)
        try insertSoup(into: container)
        let url = try await backup(of: container)

        let context = container.mainContext
        for recipe in try context.fetch(FetchDescriptor<Recipe>()) {
            context.delete(recipe)
        }
        let summary = try await restore(url, into: container)
        #expect(summary == BackupImportSummary(added: 2, updated: 0, skipped: 0))
        #expect(try recipes(in: container).count == 2)
        #expect(try context.fetch(FetchDescriptor<Recipe>()).count == 2)
    }

    @Test func anEditNotYetSavedIsBackedUp() async throws {
        let source = try makeContainer()
        let pizza = try insertPizza(into: source)
        pizza.name = "Pizza Napoletana"
        let url = try await backup(of: source)

        let target = try makeContainer()
        _ = try await restore(url, into: target)
        #expect(try recipes(in: target).map(\.name) == ["Pizza Napoletana"])
    }

    @Test func aBackupPackedAgainInTheFinderStillWorks() async throws {
        let source = try makeContainer()
        try insertPizza(into: source)
        let original = try ZipReader(url: try await backup(of: source), maximumEntrySize: 1_000_000)
        let repacked = URL.temporaryDirectory.appending(path: UUID().uuidString + ".zip")
        let writer = try ZipWriter(url: repacked)
        for entry in original.entries {
            let data = try original.contents(of: entry)
            try writer.add(path: "FavoriteRecipes-Backup/" + entry.path, data: data, compress: true)
        }
        try writer.add(path: "__MACOSX/FavoriteRecipes-Backup/._manifest.json", data: Data("x".utf8), compress: false)
        try writer.finish()

        let target = try makeContainer()
        #expect(try await restore(repacked, into: target).added == 1)
        #expect(try recipes(in: target).first?.recipeImageData == photo)
    }

    // MARK: - Shopping list and settings

    @Test func theShoppingListIsMergedAndSettingsAreOptional() async throws {
        let source = try makeContainer()
        try insertSoup(into: source)
        let sourceShopping = try makeShopping()
        let soupID = UUID()
        sourceShopping.add(ShoppingRecipe(id: soupID, title: "Kürbissuppe", servings: 2,
                                          ingredients: IngredientParser.parseLines("1 Kürbis")))
        let sourceDefaults = try makeDefaults()
        sourceDefaults.set("metric", forKey: "unitSystem")
        sourceDefaults.set(true, forKey: "inspireMeIncludesFavorites")
        sourceDefaults.set(false, forKey: CookingAnimationSettings.key)
        let url = try await backup(of: source, shopping: sourceShopping, defaults: sourceDefaults)

        let shopping = try makeShopping()
        shopping.add(ShoppingRecipe(id: UUID(), title: "Salat", servings: nil,
                                    ingredients: IngredientParser.parseLines("1 Gurke")))
        let defaults = try makeDefaults()

        let (plan, _) = try await plan(url, into: try makeContainer())
        #expect(plan.hasShoppingList && plan.hasSettings)

        let summary = try await restore(url, into: try makeContainer(), shopping: shopping, defaults: defaults)
        #expect(summary.shoppingRecipesAdded == 1)
        #expect(shopping.recipes.map(\.title) == ["Salat", "Kürbissuppe"])
        #expect(defaults.string(forKey: "unitSystem") == nil)

        // Again, now with the settings; the list already has the soup.
        let again = try await restore(url, into: try makeContainer(),
                                      options: BackupImportOptions(includeSettings: true),
                                      shopping: shopping, defaults: defaults)
        #expect(again.shoppingRecipesAdded == 0)
        #expect(defaults.string(forKey: "unitSystem") == "metric")
        #expect(defaults.bool(forKey: "inspireMeIncludesFavorites"))
        #expect(defaults.object(forKey: CookingAnimationSettings.key) as? Bool == false)
    }

    // MARK: - Refused files

    @Test func otherFilesAreRefused() throws {
        let url = URL.temporaryDirectory.appending(path: UUID().uuidString + ".zip")
        let writer = try ZipWriter(url: url)
        try writer.add(path: "manifest.json", data: Data(#"{"something": "else"}"#.utf8), compress: true)
        try writer.finish()
        #expect(throws: BackupError.notABackup) { try BackupArchiveReader(url: url) }

        try Data("hello".utf8).write(to: url)
        #expect(throws: BackupError.notABackup) { try BackupArchiveReader(url: url) }
    }

    @Test func backupsFromANewerAppAreRefused() throws {
        let url = URL.temporaryDirectory.appending(path: UUID().uuidString + ".zip")
        var manifest = BackupManifest(createdAt: .now, appVersion: "9.0", recipeCount: 0)
        manifest.version = BackupFormat.currentVersion + 1
        let writer = try ZipWriter(url: url)
        try writer.add(path: "manifest.json", data: BackupFormat.encoder().encode(manifest), compress: true)
        try writer.finish()
        #expect(throws: BackupError.newerVersion) { try BackupArchiveReader(url: url) }
    }

    @Test func unknownValuesFallBackToSafeOnes() {
        var backup = BackupRecipe(Recipe(name: "Test"))
        backup.category = "Unknown"
        backup.ingredientsType = "Hologram"
        backup.rating = 42
        backup.servings = -3
        let recipe = Recipe.restored(from: backup, images: BackupImages())
        #expect(recipe.category == .meat)
        #expect(recipe.ingredientsType == .text)
        #expect(recipe.rating == 5)
        #expect(recipe.servings == 0)
    }

    @Test func theFileNameHasTheDate() {
        let date = Date(timeIntervalSince1970: 1_796_500_000)
        #expect(BackupFormat.fileName(for: date).hasPrefix("FavoriteRecipes-Backup-20"))
        #expect(BackupFormat.fileName(for: date).hasSuffix(".zip"))
    }
}
