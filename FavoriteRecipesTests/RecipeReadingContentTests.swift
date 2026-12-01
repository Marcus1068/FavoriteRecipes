import Foundation
import Testing
@testable import FavoriteRecipes

@MainActor
struct RecipeReadingContentTests {
    @Test func textIngredientsAndStepsAreSplitIntoLines() {
        let recipe = Recipe(name: "Pasta")
        recipe.ingredientsText = "400 g spaghetti\n\n- 4 eggs"
        recipe.instructions = "1. Boil the pasta\n2. Mix with the eggs"
        let content = RecipeReadingContent(recipe: recipe)
        #expect(content.ingredientLines == CookingParser.ingredients(from: recipe.ingredientsText))
        #expect(content.ingredientLines.count == 2)
        #expect(content.steps.count == 2)
        #expect(content.hasIngredients)
        #expect(!content.isEmpty)
    }

    @Test func photoIngredientsShowThePhotoNotTheText() {
        let recipe = Recipe(name: "Cake")
        recipe.ingredientsType = .photo
        recipe.ingredientsImageData = Data([1, 2, 3])
        recipe.ingredientsText = "left over from before"
        let content = RecipeReadingContent(recipe: recipe)
        #expect(content.ingredientLines.isEmpty)
        #expect(content.ingredientsImageData == Data([1, 2, 3]))
        #expect(content.ingredientsPDFData == nil)
        #expect(content.hasIngredients)
    }

    @Test func pdfIngredientsOfferThePDF() {
        let recipe = Recipe(name: "Soup")
        recipe.ingredientsType = .pdf
        recipe.ingredientsPDFData = Data([4, 5])
        let content = RecipeReadingContent(recipe: recipe)
        #expect(content.ingredientsPDFData == Data([4, 5]))
        #expect(content.hasIngredients)
    }

    @Test func aRecipeWithOnlyANameIsEmpty() {
        let recipe = Recipe(name: "Idea")
        recipe.notes = "   \n "
        let content = RecipeReadingContent(recipe: recipe)
        #expect(content.isEmpty)
        #expect(content.notes == nil, "Blank notes are not shown")
        #expect(!content.hasFacts)
    }

    @Test func notesAloneAreWorthReading() {
        let recipe = Recipe(name: "Idea")
        recipe.notes = "  Ask grandma  "
        let content = RecipeReadingContent(recipe: recipe)
        #expect(content.notes == "Ask grandma")
        #expect(!content.isEmpty)
    }

    @Test(arguments: [\Recipe.servings, \Recipe.prepMinutes, \Recipe.cookMinutes])
    func anyKnownServingsOrTimeShowsTheFacts(fact: ReferenceWritableKeyPath<Recipe, Int?>) {
        let recipe = Recipe(name: "Stew")
        recipe[keyPath: fact] = 4
        #expect(RecipeReadingContent(recipe: recipe).hasFacts)
    }
}
