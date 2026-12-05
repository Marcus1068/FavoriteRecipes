import XCTest

/// Takes the raw screenshots for the App Store with the showcase recipes.
///
/// Skipped unless `SHOT_DIR` is set, so it does not run with the normal tests. Run it with
/// `TEST_RUNNER_SHOT_DIR=<folder> TEST_RUNNER_SHOT_LANG=de TEST_RUNNER_SHOT_DEVICE=iphone xcodebuild test …`
/// on a simulator in dark mode. The images land in `<folder>/<lang>/<device>_<nn>_<screen>.png`.
/// Each screen is opened with a launch argument (see `ShowcaseData.Screen`), so the test
/// barely has to tap and works the same on every device.
final class AppStoreScreenshotsUITests: XCTestCase {
    private let environment = ProcessInfo.processInfo.environment
    private var lang: String { environment["SHOT_LANG"] ?? "en" }
    private var device: String { environment["SHOT_DEVICE"] ?? "device" }
    private var app: XCUIApplication!

    /// The front card's name in each language (see `ShowcaseData`).
    private static let featuredRecipe = [
        "en": "Pizza with Burrata", "de": "Pizza mit Burrata", "es": "Pizza con burrata",
        "it": "Pizza con burrata", "fr": "Pizza à la burrata"
    ]
    /// The region that goes with each language, for number and date formats.
    private static let locales = ["en": "en_US", "de": "de_DE", "es": "es_ES", "it": "it_IT", "fr": "fr_FR"]

    override func setUpWithError() throws {
        guard environment["SHOT_DIR"] != nil else {
            throw XCTSkip("Only runs when SHOT_DIR is set.")
        }
        continueAfterFailure = true
    }

    func testScreenshots() throws {
        launch()
        shot(1, "recipes")

        launch(screen: "reading")
        XCTAssertTrue(app.staticTexts["reading.title"].waitForExistence(timeout: 10))
        shot(2, "reading")

        launch(screen: "cooking")
        XCTAssertTrue(app.buttons["cooking.done"].waitForExistence(timeout: 10))
        // On narrow screens ingredients and steps are tabs; show the steps.
        let tabs = app.segmentedControls["cookingTabs"]
        if tabs.exists, tabs.isHittable {
            tabs.buttons.element(boundBy: 1).tap()
        }
        shot(3, "cooking")

        launch(screen: "shopping")
        shot(4, "shopping")

        launch()
        let card = app.staticTexts[Self.featuredRecipe[lang] ?? "Pizza with Burrata"].firstMatch
        if card.waitForExistence(timeout: 10) {
            card.press(forDuration: 1.2)
            shot(5, "contextMenu")
        }
    }

    private func launch(screen: String? = nil) {
        app?.terminate()
        app = XCUIApplication()
        let locale = Self.locales[lang] ?? "en_US"
        app.launchArguments = ["-ui-testing", "-ui-showcase", "-AppleLanguages", "(\(lang))", "-AppleLocale", locale]
            + (screen.map { ["-ui-showcase-screen", $0] } ?? [])
        app.launch()
        sleep(4)
    }

    private func shot(_ number: Int, _ name: String) {
        sleep(1)
        guard let root = environment["SHOT_DIR"] else { return }
        let dir = "\(root)/\(lang)"
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let path = "\(dir)/\(device)_\(String(format: "%02d", number))_\(name).png"
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: path))
    }
}
