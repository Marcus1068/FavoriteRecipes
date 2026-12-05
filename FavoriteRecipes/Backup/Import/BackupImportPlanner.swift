import Foundation
import SwiftData

/// Compares a backup with the recipes in the app and decides what restoring it would do.
///
/// 1. Same id and the same values and files: already there, skipped.
/// 2. Same id, but something differs: changed since the backup; the user decides.
/// 3. Another id, but the same name, ingredients, steps and files: the same recipe added twice, skipped.
/// 4. Only the name matches: added, and listed so the user can check it.
/// 5. Anything else: added.
///
/// Files are only compared for recipes whose values already match, one batch at a time,
/// so a large collection does not load all its photos at once.
enum BackupImportPlanner {
    private static let batchSize = 10

    static func plan(
        reader: BackupArchiveReader,
        container: ModelContainer,
        progress: (Double) -> Void = { _ in }
    ) async throws -> BackupImportPlan {
        try container.savePendingChanges()
        let archived = try await reader.recipes()
        let index = try ExistingRecipes(container: container)

        var items: [BackupImportPlan.Item] = []
        var seen = Set<UUID>()
        for start in stride(from: 0, to: archived.count, by: batchSize) {
            let context = ModelContext(container)
            for recipe in archived[start..<min(start + batchSize, archived.count)] {
                let outcome: BackupImportPlan.Outcome
                if !seen.insert(recipe.recipe.id).inserted {
                    outcome = .identical   // The same recipe twice in one backup.
                } else {
                    outcome = try await classify(recipe, index: index, reader: reader, context: context)
                }
                items.append(BackupImportPlan.Item(recipe: recipe, outcome: outcome))
                progress(Double(items.count) / Double(max(archived.count, 1)))
            }
        }
        return BackupImportPlan(
            manifest: reader.manifest,
            items: items,
            hasShoppingList: try await reader.shoppingList() != nil,
            hasSettings: try await reader.settings() != nil
        )
    }

    private static func classify(
        _ archived: BackupArchiveRecipe,
        index: ExistingRecipes,
        reader: BackupArchiveReader,
        context: ModelContext
    ) async throws -> BackupImportPlan.Outcome {
        let backup = archived.recipe
        if let current = index.values[backup.id] {
            guard current.hasSameValues(as: backup), let recipe = try fetch(backup.id, in: context) else {
                return .changed
            }
            return try await reader.images(for: archived) == BackupImages(recipe) ? .identical : .changed
        }
        if let candidates = index.idsByContent[backup.contentKey] {
            let images = try await reader.images(for: archived)
            for id in candidates {
                if let recipe = try fetch(id, in: context), BackupImages(recipe) == images {
                    return .sameContent
                }
            }
        }
        return index.names.contains(backup.nameKey) ? .similarName : .new
    }

    static func fetch(_ id: UUID, in context: ModelContext) throws -> Recipe? {
        var descriptor = FetchDescriptor<Recipe>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    /// The recipes in the app, by id, content and name. Holds values only, no photos.
    private struct ExistingRecipes {
        var values: [UUID: BackupRecipe] = [:]
        var idsByContent: [String: [UUID]] = [:]
        var names = Set<String>()

        init(container: ModelContainer) throws {
            for recipe in try ModelContext(container).fetch(FetchDescriptor<Recipe>()) {
                let backup = BackupRecipe(recipe)
                values[recipe.id] = backup
                idsByContent[backup.contentKey, default: []].append(recipe.id)
                names.insert(backup.nameKey)
            }
        }
    }
}
