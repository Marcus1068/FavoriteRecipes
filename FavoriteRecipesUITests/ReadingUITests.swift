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

    func testTappingANeighbouringCardBringsItToTheMiddle() {
        expectCurrentCard("Carbonara", "The first card should be in the middle")
        let neighbour = app.staticTexts["Apple Pie"]
        let frame = neighbour.frame
        // The neighbour is only partly on screen: tap the photo just inside its left edge.
        app.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: min(frame.minX + 12, app.frame.maxX - 12), dy: frame.midY - 100))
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
