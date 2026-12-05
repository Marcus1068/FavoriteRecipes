import XCTest

/// Tapping a recipe card shows the whole recipe; editing and cooking start from there.
final class ReadingUITests: AppUITestCase {

    /// Taps the name on the card in the middle; the tap goes through to the card itself.
    private func openReading(of name: String) {
        expectCurrentCard(name, "The \(name) card should be on screen")
        currentCard(name).tap()
        expectExists(app.staticTexts["reading.title"], "Tapping the card should open the recipe")
    }

    func testTappingTheCardShowsTheWholeRecipe() {
        openReading(of: "Carbonara")
        XCTAssertEqual(app.staticTexts["reading.title"].label, "Carbonara")
        for ingredient in ["400 g spaghetti", "150 g guanciale", "4 egg yolks"] {
            XCTAssertTrue(app.staticTexts[ingredient].exists, "\(ingredient) should be listed")
        }
        expectExists(app.descendants(matching: .any).matching(identifier: "reading.step").firstMatch,
                     "The preparation steps should be listed")

        app.buttons["reading.close"].tap()
        expectGone(app.staticTexts["reading.title"], "Close should go back to the cards")
        expectCurrentCard("Carbonara")
    }

    func testTappingANeighbouringCardBringsItToTheMiddle() throws {
        expectCurrentCard("Carbonara", "The first card should be in the middle")
        // Off-screen neighbours can be left out of the screen tree entirely.
        let neighbour = app.staticTexts["Apple Pie"]
        try XCTSkipUnless(neighbour.exists, "No neighbouring card peeks out on this screen")
        // The neighbour's name sits 16 pt inside its card; the search field spans the content width.
        let neighbourCardMinX = neighbour.frame.minX - 16
        let contentMaxX = app.searchFields.firstMatch.frame.maxX
        try XCTSkipIf(neighbourCardMinX > contentMaxX - 8, "No neighbouring card peeks out on this screen")

        let y = neighbour.frame.midY - 100
        app.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: (neighbourCardMinX + contentMaxX) / 2, dy: y))
            .tap()
        expectCurrentCard("Apple Pie", "Tapping the neighbouring card should bring it to the middle")
        XCTAssertFalse(app.staticTexts["reading.title"].exists, "It should not open the recipe yet")
    }

    func testEditingFromTheReadingView() {
        openReading(of: "Carbonara")
        app.buttons["reading.edit"].tap()
        expectExists(app.buttons["editor.done"], "Edit should open the editor").tap()
        expectExists(app.staticTexts["reading.title"], "Closing the editor should return to the recipe")
    }

    func testDeletingInTheEditorAlsoClosesTheReadingView() {
        openReading(of: "Carbonara")
        app.buttons["reading.edit"].tap()
        expectExists(app.buttons["editor.done"], "The editor should open")
        let delete = app.buttons["editor.delete"]
        scrollTo(delete)
        delete.tap()
        expectExists(app.buttons["confirmDelete"].firstMatch, "Deleting should ask for confirmation").tap()

        expectGone(app.staticTexts["reading.title"], "The deleted recipe should not stay open")
        expectExists(app.buttons["undoButton"], "The undo banner should appear on the cards")
        expectNoCurrentCard("Carbonara", "The deleted recipe should be gone from the carousel")
    }

    func testCookingModeStartsFromTheReadingView() {
        openReading(of: "Carbonara")
        app.buttons["reading.cook"].tap()
        expectExists(app.buttons["cooking.done"], "Cooking mode should open").tap()
        expectExists(app.staticTexts["reading.title"], "Closing cooking mode should return to the recipe")
    }
}
