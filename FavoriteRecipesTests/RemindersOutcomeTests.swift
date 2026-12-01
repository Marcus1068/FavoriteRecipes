import Testing
@testable import FavoriteRecipes

/// Stands in for the Reminders app and fails with a given error, if any.
private struct FakeRemindersExporter: RemindersExporting {
    var error: (any Error)?

    func add(items: [String], listName: String) async throws {
        if let error { throw error }
    }
}

private struct UnexpectedError: Error {}

struct RemindersOutcomeTests {
    @Test func successfulExportIsAdded() async {
        let outcome = await RemindersOutcome.send(["Eggs"], listName: "Shopping", with: FakeRemindersExporter())
        #expect(outcome == .added)
        #expect(!outcome.offersSettings)
    }

    @Test func deniedAccessOffersSettings() async {
        let exporter = FakeRemindersExporter(error: RemindersError.accessDenied)
        let outcome = await RemindersOutcome.send(["Eggs"], listName: "Shopping", with: exporter)
        #expect(outcome == .denied)
        #expect(outcome.offersSettings)
    }

    @Test(arguments: [RemindersError.noList as any Error, UnexpectedError()])
    func otherErrorsFailWithoutSettings(error: any Error) async {
        let exporter = FakeRemindersExporter(error: error)
        let outcome = await RemindersOutcome.send(["Eggs"], listName: "Shopping", with: exporter)
        #expect(outcome == .failed)
        #expect(!outcome.offersSettings)
    }
}
