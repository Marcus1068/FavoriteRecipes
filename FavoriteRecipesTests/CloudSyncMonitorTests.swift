import CloudKit
import Foundation
import Testing
@testable import FavoriteRecipes

@MainActor
struct CloudSyncMonitorTests {
    private func monitor(cloud: Bool = true, account: CloudAccountStatus = .available) -> CloudSyncMonitor {
        CloudSyncMonitor(isCloudBacked: cloud, containerID: nil, account: account)
    }

    @Test func localStorageIsOff() {
        #expect(monitor(cloud: false).state == .off)
    }

    @Test func missingAccountIsOff() {
        #expect(monitor(account: .noAccount).state == .off)
        #expect(monitor(account: .restricted).state == .off)
        #expect(monitor(account: .temporarilyUnavailable).state == .problem)
    }

    @Test func runningStepShowsSyncingUntilItEnds() {
        let monitor = monitor()
        let id = UUID()
        monitor.handle(CloudSyncEvent(id: id, kind: .receive, endDate: nil))
        #expect(monitor.state == .syncing)

        let end = Date(timeIntervalSince1970: 1_000)
        monitor.handle(CloudSyncEvent(id: id, kind: .receive, endDate: end))
        #expect(monitor.state == .synced)
        #expect(monitor.lastReceived == end)
        #expect(monitor.lastSent == nil)
    }

    @Test func failedStepIsAProblemUntilTheNextSuccess() {
        let monitor = monitor()
        monitor.handle(CloudSyncEvent(id: UUID(), kind: .send, endDate: .now, problem: .storageFull))
        #expect(monitor.state == .problem)
        #expect(monitor.problem == .storageFull)
        #expect(monitor.lastSent == nil)

        monitor.handle(CloudSyncEvent(id: UUID(), kind: .send, endDate: .now))
        #expect(monitor.state == .synced)
        #expect(monitor.problem == nil)
        #expect(monitor.lastSent != nil)
    }

    @Test func cloudKitErrorsMapToProblems() {
        #expect(CloudSyncProblem(CKError(.quotaExceeded)) == .storageFull)
        #expect(CloudSyncProblem(CKError(.networkUnavailable)) == .offline)
        #expect(CloudSyncProblem(CKError(.notAuthenticated)) == .notSignedIn)
        if case .other = CloudSyncProblem(CKError(.internalError)) {} else { Issue.record("expected .other") }
    }
}
