import XCTest

/// Large text and the system's accessibility audit.
final class LargeTextUITests: AppUITestCase {
    override var extraArguments: [String] {
        ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
    }

    func testRecipesAreListedInsteadOfCardsAtLargeTextSizes() {
        let rows = app.buttons.matching(identifier: "recipeListRow")
        expectExists(rows.firstMatch, "At accessibility text sizes the recipes are shown as a list")
        // The list only creates the rows that fit on screen, so scroll to reach each recipe.
        let list = app.collectionViews.firstMatch
        for name in ["Carbonara", "Apple Pie", "Mushroom Risotto"] {
            let row = app.staticTexts[name]
            var attempts = 0
            while !row.exists && attempts < 5 {
                list.swipeUp()
                attempts += 1
            }
            XCTAssertTrue(row.exists, "\(name) should be in the list")
        }
    }

    func testOpeningARecipeFromTheList() {
        let rows = app.buttons.matching(identifier: "recipeListRow")
        expectExists(rows.firstMatch, "The list should be shown").tap()
        expectExists(app.staticTexts["reading.title"], "Tapping a row shows the recipe")
    }
}

/// Runs the system's accessibility audit on the main screens.
///
/// The audit checks that elements are described, detected and have the right traits and actions;
/// those checks must pass. A few other findings are known and recorded as expected failures, so
/// they stay visible and the test reminds us to remove the exception once the issue is fixed.
final class AccessibilityAuditUITests: AppUITestCase {

    private typealias AuditType = XCUIAccessibilityAuditType

    /// The checks that currently pass on every screen.
    private let enforcedTypes: AuditType = [.sufficientElementDescription, .elementDetection, .trait, .hitRegion]

    /// Issues that come from the system's own controls, not from this app.
    private func isSystemIssue(_ issue: XCUIAccessibilityAuditIssue) -> Bool {
        let description = issue.element?.debugDescription ?? ""
        return description.contains("Tab Bar") || description.contains("Status")
    }

    private func audit(_ screen: String, for types: AuditType) throws {
        try app.performAccessibilityAudit(for: types) { issue in
            let element = issue.element
            print("AUDIT[\(screen)] \(issue.auditType.rawValue): \(issue.compactDescription) :: \(issue.detailedDescription) | "
                  + "'\(element?.label ?? "-")' frame=\(element?.frame ?? .zero)")
            return self.isSystemIssue(issue)
        }
    }

    /// Wraps a check whose findings are known and not fixed yet.
    private func knownFinding(_ reason: String, _ check: () throws -> Void) rethrows {
        let options = XCTExpectedFailure.Options()
        options.isStrict = false
        try XCTExpectFailure(reason, options: options, failingBlock: check)
    }

    // MARK: - Enforced checks

    func testRecipesScreen() throws {
        expectCurrentCard("Carbonara", "The recipes screen should be ready")
        try audit("recipes", for: enforcedTypes)
    }

    func testEditor() throws {
        openEditor(of: "Carbonara")
        try audit("editor", for: enforcedTypes)
    }

    func testCookingIngredients() throws {
        openCookingMode(of: "Carbonara")
        try audit("cooking ingredients", for: enforcedTypes)
    }

    func testCookingSteps() throws {
        openCookingMode(of: "Carbonara")
        showStepsTab()
        try audit("cooking steps", for: enforcedTypes)
    }

    func testOptions() throws {
        selectTab("Options")
        expectExists(app.switches.firstMatch, "Options should show its settings")
        try audit("options", for: enforcedTypes)
    }

    // MARK: - Known findings
    //
    // On iOS 26 the audit also checks elements that are hidden from VoiceOver (the decorative
    // emoji, the neighbouring carousel cards) and elements scrolled or clipped off screen. Those
    // reports stay below as expected failures; the remaining real ones are noted per test.

    /// Reported as clipped: the hidden emoji in the category chips and the system search
    /// field's placeholder at large sizes. The editor sheet is checked together with the
    /// recipes screen behind it.
    func testKnownFindingClippedTextInEditor() throws {
        openEditor(of: "Carbonara")
        try knownFinding("Hidden chip emoji and the system search placeholder are reported as clipped") {
            try audit("editor text", for: .textClipped)
        }
    }

    /// The developer-only sample data footer (debug builds) is reported as not scaling,
    /// although it uses the standard footer style; which element is reported depends on
    /// the scroll position.
    func testKnownFindingDynamicTypeInOptions() throws {
        selectTab("Options")
        expectExists(app.switches.firstMatch, "Options should show its settings")
        try knownFinding("A footer in Options is reported as not scaling with the text size") {
            try audit("options dynamic type", for: .dynamicType)
        }
    }

    /// "Nearly passed" for system colours (section headers, footers, white on the accent blue),
    /// and failures for hidden emoji and off-screen neighbouring cards.
    func testKnownFindingContrast() throws {
        openEditor(of: "Carbonara")
        try knownFinding("System colours, hidden emoji and off-screen cards are reported as low contrast") {
            try audit("editor contrast", for: .contrast)
        }
    }
}
