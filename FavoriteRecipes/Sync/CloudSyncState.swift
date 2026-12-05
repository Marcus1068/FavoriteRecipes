import Foundation

/// The overall iCloud state, shown by the symbol in the recipes toolbar.
enum CloudSyncState: Equatable {
    /// Signed in, nothing running, no error.
    case synced
    /// Recipes are being received from or sent to iCloud.
    case syncing
    /// The last sync failed, or iCloud is temporarily unavailable.
    case problem
    /// Not signed in to iCloud, restricted, or the app runs on local storage only.
    case off

    var systemImage: String {
        switch self {
        case .synced: "checkmark.icloud"
        case .syncing: "arrow.triangle.2.circlepath.icloud"
        case .problem: "exclamationmark.icloud"
        case .off: "icloud.slash"
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .synced: .syncStateSynced
        case .syncing: .syncStateSyncing
        case .problem: .syncStateProblem
        case .off: .syncStateOff
        }
    }
}
