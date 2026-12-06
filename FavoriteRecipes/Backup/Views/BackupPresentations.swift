import SwiftData
import SwiftUI
import UniformTypeIdentifiers

/// The save and open dialogs, the restore preview and the result alerts of `BackupModel`.
/// Applied to the app's root view: dialogs attached to a list row may not appear, and on the
/// Mac a dialog presented from a tab that is later hidden breaks the sheets that follow.
struct BackupPresentations: ViewModifier {
    @Environment(\.modelContext) private var modelContext
    @Environment(ShoppingStore.self) private var shoppingStore
    @Environment(AppNavigation.self) private var navigation
    let model: BackupModel
    /// Whether this window performs the backup commands of the menu. Only the main window
    /// does, so a command doesn't run twice when the Mac Settings window is open too.
    let handlesMenuCommands: Bool

    func body(content: Content) -> some View {
        @Bindable var model = model
        content
            .fileExporter(isPresented: $model.isShowingSaveDialog, item: model.file,
                          defaultFilename: model.file?.url.lastPathComponent) { result in
                model.saveDialogFinished(result)
            } onCancellation: {
                model.saveDialogFinished(nil)
            }
            // A second file dialog on the same view can stop the first from appearing.
            .background {
                Color.clear
                    .fileImporter(isPresented: $model.isShowingOpenDialog, allowedContentTypes: [.zip]) { result in
                        Task { await model.open(result, container: modelContext.container) }
                    }
            }
            .sheet(item: $model.plan) { plan in
                BackupImportView(plan: plan, options: $model.options) {
                    Task { await model.restore(container: modelContext.container, shopping: shoppingStore) }
                } onCancel: {
                    model.cancelRestore()
                }
            }
            .alert(Text(.backupSavedTitle), isPresented: $model.savedRecipeCount.isPresent()) {
                Button(.ok, role: .cancel) {}
            } message: {
                Text(.backupSavedMessage(model.savedRecipeCount ?? 0))
            }
            .alert(Text(.backupRestoredTitle), isPresented: $model.summary.isPresent()) {
                Button(.ok, role: .cancel) {}
            } message: {
                if let summary = model.summary {
                    BackupSummaryText(summary: summary)
                }
            }
            .alert(Text(.backupCreateFailedTitle), isPresented: $model.createError.isPresent()) {
                Button(.ok, role: .cancel) {}
            } message: {
                Text(model.createError?.message ?? .backupErrorUnreadable)
            }
            .alert(Text(.backupRestoreFailedTitle), isPresented: $model.restoreError.isPresent()) {
                Button(.ok, role: .cancel) {}
            } message: {
                Text(model.restoreError?.message ?? .backupErrorUnreadable)
            }
            .onChange(of: navigation.requestedAction, initial: true) {
                performRequestedAction()
            }
    }

    /// The backup commands of the Mac and iPad menu.
    private func performRequestedAction() {
        guard handlesMenuCommands else { return }
        switch navigation.consumeRequestedAction(on: .options) {
        case .createBackup:
            Task { await model.create(container: modelContext.container, shopping: shoppingStore) }
        case .restoreBackup:
            if !model.isBusy { model.isShowingOpenDialog = true }
        default:
            break
        }
    }
}

extension View {
    /// Adds the dialogs and alerts for creating and restoring backups.
    func backupPresentations(_ model: BackupModel, handlesMenuCommands: Bool = true) -> some View {
        modifier(BackupPresentations(model: model, handlesMenuCommands: handlesMenuCommands))
    }
}
