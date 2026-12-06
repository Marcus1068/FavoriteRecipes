import Foundation
import Testing
@testable import FavoriteRecipes

struct RecipeDropTests {
    @Test func webPageIsImported() throws {
        let url = try #require(URL(string: "https://example.com/pasta"))
        #expect(RecipeDrop.action(for: url) == .importRecipe(address: "https://example.com/pasta"))
    }

    @Test func recipeFileIsOpened() {
        let url = URL(filePath: "/tmp/Pizza.FavoriteRecipe")
        #expect(RecipeDrop.action(for: url) == .openRecipeFile(url))
    }

    @Test(arguments: ["file:///tmp/photo.jpg", "mailto:someone@example.com", "ftp://example.com/x"])
    func otherItemsAreIgnored(address: String) throws {
        let url = try #require(URL(string: address))
        #expect(RecipeDrop.action(for: url) == nil)
    }
}
