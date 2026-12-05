import CloudKit
import CoreData
import Foundation
import Observation
import OSLog

/// Watches the iCloud account and the recipe sync, for the iCloud symbol and its status card.
///
/// SwiftData syncs through `NSPersistentCloudKitContainer`, which reports each setup, import and
/// export as an event; the monitor turns those into "syncing", "last received", "last sent" and
/// the last problem. The shopping list syncs separately (see `ShoppingStore`).
@Observable
final class CloudSyncMonitor {
    /// Whether recipes are stored in iCloud at all; `false` when the app fell back to local storage.
    let isCloudBacked: Bool
    private(set) var account: CloudAccountStatus
    private(set) var lastReceived: Date?
    private(set) var lastSent: Date?
    private(set) var problem: CloudSyncProblem?
    private var running: Set<UUID> = []

    private let containerID: String?
    private let logger = Logger(subsystem: "de.marcus-deuss.FavoriteRecipes", category: "Sync")

    /// - Parameters:
    ///   - isCloudBacked: Whether the model container syncs with CloudKit.
    ///   - containerID: The CloudKit container to ask for the account; `nil` skips the check
    ///     and leaves `account` as given (tests, UI tests).
    init(isCloudBacked: Bool, containerID: String?, account: CloudAccountStatus = .checking) {
        self.isCloudBacked = isCloudBacked
        self.containerID = containerID
        self.account = account
    }

    /// Starts listening for sync events and account changes. The monitor lives as long as the app,
    /// so the observers are never removed.
    func start() {
        guard let containerID else { return }
        let center = NotificationCenter.default
        center.addObserver(forName: NSPersistentCloudKitContainer.eventChangedNotification,
                           object: nil, queue: .main) { [weak self] notification in
            let key = NSPersistentCloudKitContainer.eventNotificationUserInfoKey
            guard let event = notification.userInfo?[key] as? NSPersistentCloudKitContainer.Event else { return }
            let kind: CloudSyncEvent.Kind = switch event.type {
            case .import: .receive
            case .export: .send
            default: .setup
            }
            let failed = !event.succeeded && event.endDate != nil
            let update = CloudSyncEvent(id: event.identifier, kind: kind, endDate: event.endDate,
                                        problem: failed ? event.error.map(CloudSyncProblem.init) : nil)
            MainActor.assumeIsolated { self?.handle(update) }
        }
        center.addObserver(forName: .CKAccountChanged, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.refreshAccount() }
        }
        refreshAccount(containerID: containerID)
    }

    // MARK: - State

    var state: CloudSyncState {
        guard isCloudBacked else { return .off }
        switch account {
        case .noAccount, .restricted: return .off
        case .temporarilyUnavailable: return .problem
        case .checking, .available: break
        }
        if !running.isEmpty { return .syncing }
        return problem == nil ? .synced : .problem
    }

    var isSyncing: Bool { !running.isEmpty }

    /// Applies one sync event. A step that finishes without an error clears an earlier problem.
    func handle(_ event: CloudSyncEvent) {
        guard let endDate = event.endDate else {
            running.insert(event.id)
            return
        }
        running.remove(event.id)
        if let problem = event.problem {
            self.problem = problem
            logger.error("iCloud sync failed: \(String(describing: problem), privacy: .public)")
            return
        }
        problem = nil
        switch event.kind {
        case .receive: lastReceived = endDate
        case .send: lastSent = endDate
        case .setup: break
        }
    }

    // MARK: - Account

    private func refreshAccount() {
        guard let containerID else { return }
        refreshAccount(containerID: containerID)
    }

    private func refreshAccount(containerID: String) {
        Task {
            do {
                account = CloudAccountStatus(try await CKContainer(identifier: containerID).accountStatus())
            } catch {
                logger.error("iCloud account status unavailable: \(error, privacy: .public)")
                account = .temporarilyUnavailable
            }
        }
    }
}
