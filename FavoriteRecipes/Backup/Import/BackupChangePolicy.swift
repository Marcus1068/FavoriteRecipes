import Foundation

/// What to do with recipes that changed since the backup was made.
enum BackupChangePolicy: CaseIterable, Identifiable {
    /// Keep the recipe as it is in the app now.
    case keepCurrent
    /// Replace it with the version from the backup.
    case useBackup
    /// Keep the current one and add the backup's version as another recipe.
    case keepBoth

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .keepCurrent: .backupKeepCurrent
        case .useBackup: .backupUseBackup
        case .keepBoth: .backupKeepBoth
        }
    }
}
