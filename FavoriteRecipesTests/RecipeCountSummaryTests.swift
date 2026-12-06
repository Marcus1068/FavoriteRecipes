import Testing
@testable import FavoriteRecipes

/// The count under "My Recipes" shows all recipes, or how many a search or filter leaves.
struct RecipeCountSummaryTests {
    @Test func noRecipesShowsNothing() {
        #expect(RecipeCountSummary(shown: 0, total: 0) == .none)
    }

    @Test func everythingShownCountsAll() {
        #expect(RecipeCountSummary(shown: 5, total: 5) == .all(5))
        #expect(RecipeCountSummary(shown: 1, total: 1) == .all(1))
    }

    @Test func aFilterShowsShownOfTotal() {
        #expect(RecipeCountSummary(shown: 3, total: 5) == .filtered(shown: 3, total: 5))
        #expect(RecipeCountSummary(shown: 0, total: 5) == .filtered(shown: 0, total: 5))
    }
}
