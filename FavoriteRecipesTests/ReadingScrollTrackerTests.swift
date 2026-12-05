import Testing
@testable import FavoriteRecipes

/// The reading view remembers its topmost row so it can scroll back after the iPhone Duo unfolds.
@MainActor
struct ReadingScrollTrackerTests {
    @Test func anchorsFollowTheOrderOfTheRecipe() {
        #expect(ReadingAnchor.ingredient(7) < .step(0))
        #expect(ReadingAnchor.step(0) < .step(1))
        #expect(ReadingAnchor.step(9) < .notes)
        #expect(ReadingAnchor.notes < .source)
        #expect(ReadingAnchor.source < .history)
    }

    @Test func theTopmostVisibleRowIsTheAnchor() {
        let tracker = ReadingScrollTracker()
        tracker.setAtTop(false)
        tracker.setVisible(.step(1), true)
        tracker.setVisible(.ingredient(3), true)
        tracker.setVisible(.step(0), true)
        #expect(tracker.topAnchor == .ingredient(3))

        tracker.setVisible(.ingredient(3), false)
        #expect(tracker.topAnchor == .step(0))
    }

    @Test func atTheTopThereIsNothingToScrollBackTo() {
        let tracker = ReadingScrollTracker()
        tracker.setVisible(.ingredient(0), true)
        #expect(tracker.topAnchor == nil)
    }

    @Test func changesAreOnlyReportedOnceReporting() {
        let tracker = ReadingScrollTracker()
        var reported: [ReadingAnchor?] = []
        tracker.onTopAnchorChange = { reported.append($0) }

        // The rebuilt list first shows its top rows; these must not replace the saved position.
        tracker.setVisible(.ingredient(0), true)
        tracker.setAtTop(false)
        #expect(reported.isEmpty)

        tracker.isReporting = true
        tracker.setVisible(.ingredient(0), false)
        tracker.setVisible(.step(2), true)
        tracker.setAtTop(true)
        #expect(reported == [nil, .step(2), nil])
    }
}
