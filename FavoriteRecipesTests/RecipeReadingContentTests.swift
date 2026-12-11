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

    @Test(arguments: ReadingFact.allCases)
    func anyKnownServingsOrTimeShowsTheFacts(fact: ReadingFact) {
        let recipe = Recipe(name: "Stew")
        fact.set(4, on: recipe)
        #expect(RecipeReadingContent(recipe: recipe).hasFacts)
    }
}

/// The facts a recipe can show. Test arguments must be `Sendable`, which key paths into the
/// main-actor `Recipe` are not.
nonisolated enum ReadingFact: CaseIterable, Sendable {
    case servings, prepMinutes, cookMinutes

    @MainActor func set(_ value: Int, on recipe: Recipe) {
        switch self {
        case .servings:    recipe.servings = value
        case .prepMinutes: recipe.prepMinutes = value
        case .cookMinutes: recipe.cookMinutes = value
        }
    }
}
