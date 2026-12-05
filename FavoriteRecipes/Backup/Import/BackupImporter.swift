import Foundation
import SwiftData

/// Restores a backup as planned by `BackupImportPlanner`.
///
/// Recipes are saved in small batches, so an interrupted restore keeps what was already added,
/// and restoring the same backup again simply skips those.
enum BackupImporter {
    private static let batchSize = 10

    static func restore(
        _ plan: BackupImportPlan,
        options: BackupImportOptions,
        reader: BackupArchiveReader,
        container: ModelContainer,
        shopping: ShoppingStore,
        defaults: UserDefaults = .standard,
        progress: (Double) -> Void = { _ in }
    ) async throws -> BackupImportSummary {
        try container.savePendingChanges()
        var summary = BackupImportSummary()
        var done = 0
        for start in stride(from: 0, to: plan.items.count, by: batchSize) {
            let context = ModelContext(container)
            for item in plan.items[start..<min(start + batchSize, plan.items.count)] {
                try await restore(item, policy: options.changes, reader: reader, context: context, summary: &summary)
                done += 1
                progress(Double(done) / Double(max(plan.items.count, 1)))
            }
            do {
                try context.save()
            } catch {
                throw BackupError.writeFailed
            }
        }

        if options.includeShoppingList, let list = try await reader.shoppingList() {
            summary.shoppingRecipesAdded = shopping.merge(backupData: list)
        }
        if options.includeSettings, let settings = try await reader.settings() {
            settings.apply(to: defaults)
        }
        return summary
    }

    private static func restore(
        _ item: BackupImportPlan.Item,
        policy: BackupChangePolicy,
        reader: BackupArchiveReader,
        context: ModelContext,
        summary: inout BackupImportSummary
    ) async throws {
        let backup = item.recipe.recipe
        switch (item.outcome, policy) {
        case (.new, _), (.similarName, _):
            context.insert(Recipe.restored(from: backup, images: try await reader.images(for: item.recipe)))
            summary.added += 1
        case (.changed, .useBackup):
            guard let recipe = try BackupImportPlanner.fetch(backup.id, in: context) else {
                // Deleted in the meantime: bring it back.
                context.insert(Recipe.restored(from: backup, images: try await reader.images(for: item.recipe)))
                summary.added += 1
                return
            }
            recipe.restore(backup, images: try await reader.images(for: item.recipe))
            summary.updated += 1
        case (.changed, .keepBoth):
            let copy = Recipe.restored(from: backup, images: try await reader.images(for: item.recipe))
            copy.id = UUID()
            context.insert(copy)
            summary.added += 1
        case (.changed, .keepCurrent), (.identical, _), (.sameContent, _):
            summary.skipped += 1
        }
    }
}
