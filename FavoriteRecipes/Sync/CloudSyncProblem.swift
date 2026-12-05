import CloudKit
import Foundation

/// Why the last iCloud sync failed, in words a person can act on.
nonisolated enum CloudSyncProblem: Equatable, Sendable {
    case storageFull
    case offline
    case notSignedIn
    /// Any other error, with the system's description.
    case other(String)

    init(_ error: Error) {
        switch (error as? CKError)?.code {
        case .quotaExceeded: self = .storageFull
        case .networkUnavailable, .networkFailure, .serviceUnavailable, .requestRateLimited, .zoneBusy: self = .offline
        case .notAuthenticated: self = .notSignedIn
        default: self = .other(error.localizedDescription)
        }
    }

    var message: LocalizedStringResource {
        switch self {
        case .storageFull: .syncProblemStorageFull
        case .offline: .syncProblemOffline
        case .notSignedIn: .syncProblemNotSignedIn
        case .other(let description): "\(description)"
        }
    }
}
