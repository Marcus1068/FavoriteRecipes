import Foundation
import SwiftData
import Testing
@testable import FavoriteRecipes

/// Shared set-up for the backup tests: in-memory stores and a sample recipe with photo, PDF and history.
@MainActor
protocol BackupTesting {}

extension BackupTesting {
    var photo: Data { Data([0xFF, 0xD8, 0xFF, 0xE0] + (0..<2_000).map { UInt8(truncatingIfNeeded: $0) }) }
    var otherPhoto: Data { Data([0xFF, 0xD8, 0xFF, 0xE1] + (0..<2_000).map { UInt8(truncatingIfNeeded: $0 * 7) }) }
    var pdf: Data { Data("%PDF-1.4 ingredients".utf8) }

    func makeContainer() throws -> ModelContainer {
        try ModelContainer(for: Recipe.self,
                           configurations: ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none))
    }

    func makeDefaults() throws -> UserDefaults {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    func makeShopping() throws -> ShoppingStore {
        ShoppingStore(defaults: try makeDefaults())
    }

    @discardableResult
    func insertPizza(into container: ModelContainer, id: UUID = UUID()) throws -> Recipe {
        let recipe = Recipe(name: "Pizza Margherita", category: .vegetarian, isFavorite: true)
        recipe.id = id
        recipe.createdAt = Date(timeIntervalSince1970: 1_700_000_000)
        recipe.rating = 5
        recipe.tags = ["Italien", "Ofen"]
        recipe.ingredientsText = "500 g Mehl\n1 Würfel Hefe"
        recipe.instructions = "Teig kneten. Belegen. Backen."
        recipe.servings = 4
        recipe.prepMinutes = 30
        recipe.sourceURLString = "https://example.com/pizza"
        recipe.recipeImageData = photo
        recipe.ingredientsPDFData = pdf
        recipe.markCooked(on: Date(timeIntervalSince1970: 1_710_000_000), note: "Mehr Basilikum")
        container.mainContext.insert(recipe)
        try container.mainContext.save()
        return recipe
    }

    func insertSoup(into container: ModelContainer) throws {
        let soup = Recipe(name: "Kürbissuppe", category: .soup)
        soup.ingredientsText = "1 Kürbis"
        container.mainContext.insert(soup)
        try container.mainContext.save()
    }

    func backup(of container: ModelContainer, shopping: ShoppingStore? = nil,
                defaults: UserDefaults? = nil) async throws -> URL {
        let url = URL.temporaryDirectory.appending(path: UUID().uuidString + ".zip")
        try await BackupExporter.export(container: container, shopping: shopping ?? makeShopping(),
                                        defaults: defaults ?? makeDefaults(), to: url)
        return url
    }

    func plan(_ url: URL, into container: ModelContainer) async throws -> (BackupImportPlan, BackupArchiveReader) {
        let reader = try BackupArchiveReader(url: url)
        return (try await BackupImportPlanner.plan(reader: reader, container: container), reader)
    }

    // Optional, because a default argument value is not main actor isolated.
    func restore(_ url: URL, into container: ModelContainer, options: BackupImportOptions? = nil,
                 shopping: ShoppingStore? = nil, defaults: UserDefaults? = nil) async throws -> BackupImportSummary {
        let (plan, reader) = try await self.plan(url, into: container)
        return try await BackupImporter.restore(plan, options: options ?? .init(), reader: reader, container: container,
                                                shopping: shopping ?? makeShopping(),
                                                defaults: defaults ?? makeDefaults())
    }

    func recipes(in container: ModelContainer) throws -> [Recipe] {
        try ModelContext(container).fetch(FetchDescriptor<Recipe>(sortBy: [SortDescriptor(\.name)]))
    }
}
