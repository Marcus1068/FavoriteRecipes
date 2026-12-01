import Foundation

/// What the reading view shows for a recipe. Worked out in one place, so the view stays simple
/// and the rules (which sections appear, how text is split) can be tested.
struct RecipeReadingContent {
    /// Ingredient lines when the ingredients are stored as text.
    let ingredientLines: [String]
    let ingredientsImageData: Data?
    let ingredientsPDFData: Data?
    let steps: [String]
    let notes: String?
    /// Servings or a preparation or cooking time is known.
    let hasFacts: Bool

    init(recipe: Recipe) {
        switch recipe.ingredientsType {
        case .text:
            ingredientLines = CookingParser.ingredients(from: recipe.ingredientsText)
            ingredientsImageData = nil
            ingredientsPDFData = nil
        case .photo:
            ingredientLines = []
            ingredientsImageData = recipe.ingredientsImageData
            ingredientsPDFData = nil
        case .pdf:
            ingredientLines = []
            ingredientsImageData = nil
            ingredientsPDFData = recipe.ingredientsPDFData
        }
        steps = CookingParser.steps(from: recipe.instructions)
        let trimmedNotes = recipe.notes?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        notes = trimmedNotes.isEmpty ? nil : trimmedNotes
        hasFacts = recipe.servings != nil || recipe.prepMinutes != nil || recipe.cookMinutes != nil
    }

    var hasIngredients: Bool {
        !ingredientLines.isEmpty || ingredientsImageData != nil || ingredientsPDFData != nil
    }

    /// Nothing to read yet: the reading view then points to the editor.
    var isEmpty: Bool {
        !hasIngredients && steps.isEmpty && notes == nil
    }
}
