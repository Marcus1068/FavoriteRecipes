import CoreGraphics
import Testing
@testable import FavoriteRecipes

struct RecipesPageMetricsTests {
    /// The height the folded iPhone Duo leaves for the Recipes page.
    private let foldedDuoHeight: CGFloat = 504

    @Test func regularSizesFitATallScreen() {
        let metrics = RecipesPageMetrics(showsFavorites: true, timerCount: 0)
        #expect(!metrics.isCompact(visibleHeight: 760))
    }

    @Test func foldedDuoWithFavoritesUsesCompactSizesAndFits() {
        let metrics = RecipesPageMetrics(showsFavorites: true, timerCount: 0)
        #expect(metrics.isCompact(visibleHeight: foldedDuoHeight))
        #expect(metrics.minimumHeight(compact: true) <= foldedDuoHeight)
    }

    @Test func foldedDuoWithoutFavoritesKeepsRegularSizes() {
        let metrics = RecipesPageMetrics(showsFavorites: false, timerCount: 0)
        #expect(!metrics.isCompact(visibleHeight: foldedDuoHeight))
        #expect(metrics.minimumHeight(compact: false) <= foldedDuoHeight)
    }

    @Test func compactSizesNeedLessHeight() {
        let metrics = RecipesPageMetrics(showsFavorites: true, timerCount: 1)
        #expect(metrics.minimumHeight(compact: true) < metrics.minimumHeight(compact: false))
    }

    @Test func runningTimersAndLargerTextNeedMoreHeight() {
        let plain = RecipesPageMetrics(showsFavorites: false, timerCount: 0)
        let withTimers = RecipesPageMetrics(showsFavorites: false, timerCount: 2)
        let largerText = RecipesPageMetrics(showsFavorites: false, timerCount: 0, textScale: 1.3)
        #expect(withTimers.minimumHeight(compact: false) == plain.minimumHeight(compact: false) + 32 + 2 * 72)
        #expect(largerText.minimumHeight(compact: false) > plain.minimumHeight(compact: false))
    }

    @Test func unmeasuredHeightIsNotCompact() {
        #expect(!RecipesPageMetrics(showsFavorites: true, timerCount: 0).isCompact(visibleHeight: 0))
    }
}
