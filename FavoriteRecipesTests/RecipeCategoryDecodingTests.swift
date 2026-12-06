import Foundation
import Testing
@testable import FavoriteRecipes

/// Categories are stored by raw value; unknown values from newer app versions must not fail.
struct RecipeCategoryDecodingTests {
    @Test(arguments: RecipeCategory.allCases)
    func knownCategoriesRoundTrip(category: RecipeCategory) throws {
        let data = try JSONEncoder().encode(category)
        #expect(String(bytes: data, encoding: .utf8) == "\"\(category.rawValue)\"")
        #expect(try JSONDecoder().decode(RecipeCategory.self, from: data) == category)
    }

    @Test func anUnknownCategoryFallsBack() throws {
        let data = Data("\"Barbecue\"".utf8)
        #expect(try JSONDecoder().decode(RecipeCategory.self, from: data) == RecipeCategory.fallback)
    }

    @Test func everyCategoryCanBeSuggested() {
        let suggested = Set(SuggestedCategory.allCases.map(\.recipeCategory))
        #expect(suggested == Set(RecipeCategory.allCases))
    }
}
