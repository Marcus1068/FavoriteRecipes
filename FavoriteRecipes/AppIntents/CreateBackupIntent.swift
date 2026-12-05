import AppIntents
import SwiftData
import UniformTypeIdentifiers

/// Creates a backup file for the Shortcuts app, e.g. to save it to iCloud Drive every week
/// with a personal automation.
struct CreateBackupIntent: AppIntent {
    static let title: LocalizedStringResource = "Create Backup"
    static let description = IntentDescription(
        "Saves all recipes with their photos, the shopping list and the settings in a ZIP file."
    )
    static let supportedModes: IntentModes = .background

    @Dependency private var modelContainer: ModelContainer
    @Dependency private var shoppingStore: ShoppingStore

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<IntentFile> {
        let backup = try await BackupExporter.exportToTemporaryFile(container: modelContainer, shopping: shoppingStore)
        return .result(value: IntentFile(fileURL: backup.url, filename: backup.url.lastPathComponent, type: .zip))
    }
}
