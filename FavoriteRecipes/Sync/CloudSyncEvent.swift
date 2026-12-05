import Foundation

/// One recipe sync step (setup, receive or send) as reported by the store.
struct CloudSyncEvent {
    enum Kind { case setup, receive, send }
    var id: UUID
    var kind: Kind
    /// `nil` while the step is still running.
    var endDate: Date?
    var problem: CloudSyncProblem?
}
