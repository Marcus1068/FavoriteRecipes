import Foundation

/// A recipe as "What Can I Cook?" compares it: its id, title and parsed ingredients.
struct PantryRecipe: Identifiable, Equatable {
    let id: UUID
    let title: String
    let servings: Int?
    let ingredients: [Ingredient]
}

extension PantryRecipe {
    /// The recipe's ingredients as text; `nil` when they are only a photo or a PDF.
    init?(_ recipe: Recipe) {
        let ingredients = IngredientParser.parseLines(recipe.ingredientsText)
        guard !ingredients.isEmpty else { return nil }
        self.init(id: recipe.id, title: recipe.displayName, servings: recipe.servings, ingredients: ingredients)
    }
}
