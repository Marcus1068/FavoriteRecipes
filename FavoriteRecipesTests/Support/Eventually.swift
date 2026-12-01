import Foundation

/// Waits until `condition` holds, checking every few milliseconds, and returns whether it did
/// before the time ran out. For code that finishes its work in unstructured tasks: a fixed sleep
/// is either slow or flaky when the machine is busy, this returns as soon as the work is done.
@MainActor
func eventually(timeout: Duration = .seconds(2), _ condition: () -> Bool) async -> Bool {
    let clock = ContinuousClock()
    let deadline = clock.now.advanced(by: timeout)
    while clock.now < deadline {
        if condition() { return true }
        try? await Task.sleep(for: .milliseconds(5))
    }
    return condition()
}
