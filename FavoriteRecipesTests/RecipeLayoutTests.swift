import Testing
@testable import FavoriteRecipes

struct RecipeLayoutTests {
    @Test func carouselStaysCarousel() {
        #expect(RecipeLayout.effective(.carousel) == .carousel)
    }

    /// The tests run on the iPhone simulator, where only the carousel is offered.
    @Test func gridFallsBackToCarouselWhereUnavailable() {
        #expect(!RecipeLayout.isGridAvailable)
        #expect(RecipeLayout.effective(.grid) == .carousel)
    }

    @Test func storedValuesRoundTrip() {
        for layout in RecipeLayout.allCases {
            #expect(RecipeLayout(rawValue: layout.rawValue) == layout)
        }
    }
}
