import SwiftData
import SwiftUI

/// The "Backup" section of the Options screen: create a backup file, or restore one.
/// The dialogs it opens live in `BackupPresentations`, on the whole screen.
struct BackupSection: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(ShoppingStore.self) private var shoppingStore
    let model: BackupModel

    var body: some View {
        Section {
            if let activity = model.activity {
                BackupProgressRow(title: activity.title, progress: model.progress)
            }
            Button(.createBackup, systemImage: "archivebox") {
                Task { await model.create(container: modelContext.container, shopping: shoppingStore) }
            }
            .disabled(model.isBusy)
            .accessibilityIdentifier("createBackupButton")

            Button(.restoreBackup, systemImage: "clock.arrow.circlepath") {
                model.isShowingOpenDialog = true
            }
            .disabled(model.isBusy)
            .accessibilityIdentifier("restoreBackupButton")
        } header: {
            Label(.backup, systemImage: "externaldrive.badge.timemachine")
        } footer: {
            Text(.backupFooter)
        }
    }
}
