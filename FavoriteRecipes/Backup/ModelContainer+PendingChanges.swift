import SwiftData

extension ModelContainer {
    /// Saves changes the app's main context has not written to the store yet.
    ///
    /// Backups read and write through their own contexts, which only see the store. Without this,
    /// a recipe edited or deleted moments ago (autosave runs later) would be backed up in its old
    /// state, or would still count as present when restoring.
    func savePendingChanges() throws {
        if mainContext.hasChanges {
            try mainContext.save()
        }
    }
}
