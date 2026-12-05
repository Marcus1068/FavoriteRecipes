import Foundation
import SwiftData

/// Writes all recipes, the shopping list and the settings into a backup file.
///
/// Recipes are read in small batches, each in its own model context that is dropped afterwards,
/// so photos never pile up in memory however many recipes there are. The file itself is written
/// by `BackupArchiveWriter` away from the main actor.
enum BackupExporter {
    private static let batchSize = 10

    /// Writes a backup into a new temporary folder and returns the file. The caller moves or
    /// deletes it.
    static func exportToTemporaryFile(
        container: ModelContainer,
        shopping: ShoppingStore,
        defaults: UserDefaults = .standard,
        date: Date = .now,
        progress: (Double) -> Void = { _ in }
    ) async throws -> (url: URL, recipeCount: Int) {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        } catch {
            throw BackupError.writeFailed
        }
        let url = folder.appending(path: BackupFormat.fileName(for: date))
        let count = try await export(container: container, shopping: shopping, defaults: defaults,
                                     to: url, date: date, progress: progress)
        return (url, count)
    }

    /// Writes a backup to `url` and returns how many recipes it holds.
    @discardableResult
    static func export(
        container: ModelContainer,
        shopping: ShoppingStore,
        defaults: UserDefaults = .standard,
        to url: URL,
        date: Date = .now,
        progress: (Double) -> Void = { _ in }
    ) async throws -> Int {
        do {
            try container.savePendingChanges()
            let ids = try recipeIDs(in: container)
            let writer = try BackupArchiveWriter(url: url, date: date)
            try await writer.add(manifest: BackupManifest(createdAt: date, appVersion: appVersion,
                                                          recipeCount: ids.count))
            var written = 0
            for start in stride(from: 0, to: ids.count, by: batchSize) {
                let batch = Array(ids[start..<min(start + batchSize, ids.count)])
                let context = ModelContext(container)
                let descriptor = FetchDescriptor<Recipe>(predicate: #Predicate { batch.contains($0.id) })
                let recipes = try context.fetch(descriptor)
                for recipe in recipes {
                    try await writer.add(BackupRecipe(recipe), images: BackupImages(recipe))
                    written += 1
                    progress(Double(written) / Double(max(ids.count, 1)))
                }
            }
            if let shoppingList = shopping.backupData() {
                try await writer.add(shoppingList: shoppingList)
            }
            try await writer.add(settings: BackupSettings(defaults: defaults))
            try await writer.finish()
            return written
        } catch {
            try? FileManager.default.removeItem(at: url)
            throw error is BackupError ? error : BackupError.writeFailed
        }
    }

    /// The ids of all recipes, oldest first, without loading anything else.
    private static func recipeIDs(in container: ModelContainer) throws -> [UUID] {
        var descriptor = FetchDescriptor<Recipe>(sortBy: [SortDescriptor(\.createdAt)])
        descriptor.propertiesToFetch = [\.id, \.createdAt]
        return try ModelContext(container).fetch(descriptor).map(\.id)
    }

    private static var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }
}
