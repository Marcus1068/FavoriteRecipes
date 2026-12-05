import CloudKit
import Foundation

/// The iCloud account as far as the app can see it.
enum CloudAccountStatus: Equatable {
    case checking
    case available
    case noAccount
    case restricted
    case temporarilyUnavailable

    init(_ status: CKAccountStatus) {
        switch status {
        case .available: self = .available
        case .noAccount: self = .noAccount
        case .restricted: self = .restricted
        case .temporarilyUnavailable: self = .temporarilyUnavailable
        default: self = .checking
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .checking: .syncAccountChecking
        case .available: .syncAccountAvailable
        case .noAccount: .syncAccountNone
        case .restricted: .syncAccountRestricted
        case .temporarilyUnavailable: .syncAccountUnavailable
        }
    }
}
