import Foundation
import OSLog
import SwiftData

/// Drives creating and restoring backups for the Options screen: progress, the save and open
/// dialogs, the restore preview and the result.
@Observable
final class BackupModel {
    enum Activity: Equatable {
        case creating, reading, restoring

        var title: LocalizedStringResource {
            switch self {
            case .creating: .backupCreating
            case .reading: .backupReading
            case .restoring: .backupRestoring
            }
        }
    }

    private(set) var activity: Activity?
    private(set) var progress = 0.0

    /// The backup waiting for the save dialog.
    private(set) var file: BackupFile?
    var isShowingSaveDialog = false
    var isShowingOpenDialog = false
    /// How many recipes the last saved backup holds, for the confirmation.
    var savedRecipeCount: Int?

    /// The restore preview; set while it is showing.
    var plan: BackupImportPlan?
    var options = BackupImportOptions()
    var summary: BackupImportSummary?

    var createError: BackupError?
    var restoreError: BackupError?

    private var reader: BackupArchiveReader?
    private var openedURL: URL?
    private var createdCount = 0
    private let logger = Logger(subsystem: "de.marcus-deuss.FavoriteRecipes", category: "Backup")

    var isBusy: Bool { activity != nil }

    // MARK: - Creating

    /// Writes the backup to a temporary file, then shows the save dialog.
    func create(container: ModelContainer, shopping: ShoppingStore) async {
        guard !isBusy else { return }
        start(.creating)
        defer { activity = nil }
        do {
            let result = try await BackupExporter.exportToTemporaryFile(container: container, shopping: shopping) {
                self.progress = $0
            }
            file = BackupFile(url: result.url)
            createdCount = result.recipeCount
            isShowingSaveDialog = true
        } catch {
            logger.error("Creating a backup failed: \(error, privacy: .public)")
            createError = BackupError(error)
        }
    }

    /// Called by the save dialog when it closes.
    func saveDialogFinished(_ result: Result<URL, Error>?) {
        if case .success = result {
            savedRecipeCount = createdCount
        } else if case .failure(let error) = result {
            logger.error("Saving the backup failed: \(error, privacy: .public)")
            createError = .writeFailed
        }
        if let file {
            try? FileManager.default.removeItem(at: file.url.deletingLastPathComponent())
        }
        file = nil
    }

    // MARK: - Restoring

    /// Reads the chosen file and works out what restoring it would do.
    func open(_ result: Result<URL, Error>, container: ModelContainer) async {
        guard !isBusy, case .success(let url) = result else { return }
        start(.reading)
        defer { activity = nil }
        openedURL = url.startAccessingSecurityScopedResource() ? url : nil
        do {
            let reader = try BackupArchiveReader(url: url)
            let plan = try await BackupImportPlanner.plan(reader: reader, container: container) { self.progress = $0 }
            self.reader = reader
            options = BackupImportOptions()
            options.includeShoppingList = plan.hasShoppingList
            self.plan = plan
        } catch {
            logger.error("Reading a backup failed: \(error, privacy: .public)")
            restoreError = BackupError(error)
            closeFile()
        }
    }

    /// Restores the previewed backup with the chosen options.
    func restore(container: ModelContainer, shopping: ShoppingStore) async {
        guard let plan, let reader, !isBusy else { return }
        self.plan = nil
        start(.restoring)
        defer {
            activity = nil
            closeFile()
        }
        do {
            summary = try await BackupImporter.restore(plan, options: options, reader: reader,
                                                       container: container, shopping: shopping) {
                self.progress = $0
            }
        } catch {
            logger.error("Restoring a backup failed: \(error, privacy: .public)")
            restoreError = BackupError(error)
        }
    }

    /// Closes the preview without restoring anything.
    func cancelRestore() {
        plan = nil
        closeFile()
    }

    private func start(_ activity: Activity) {
        progress = 0
        self.activity = activity
    }

    private func closeFile() {
        reader = nil
        openedURL?.stopAccessingSecurityScopedResource()
        openedURL = nil
    }
}
