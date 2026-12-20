import Foundation

/// A recipe on the shopping list, with its ingredients already scaled to the servings the user wants.
struct ShoppingRecipe: Codable, Equatable, Identifiable {
    /// The recipe's id, so adding the same recipe again replaces it instead of doubling it.
    var id: UUID
    var title: String
    var servings: Int?
    var ingredients: [Ingredient]

    /// This entry after its recipe was edited.
    ///
    /// An entry added at the servings the recipe was written for follows new servings; an entry
    /// the user scaled keeps its servings, and new ingredients are scaled to them.
    /// - Parameters:
    ///   - ingredients: The recipe's new ingredients, unscaled; `nil` when they did not change.
    ///   - servings: The servings the recipe is written for now.
    ///   - previousServings: The servings it was written for before the edit.
    func updated(title: String, ingredients newIngredients: [Ingredient]?,
                 servings recipeServings: Int?, previousServings: Int?) -> ShoppingRecipe {
        var copy = self
        copy.title = title
        guard let newIngredients else { return copy }
        if servings == nil || servings == previousServings {
            copy.servings = recipeServings
            copy.ingredients = newIngredients
        } else if let wanted = servings, let base = recipeServings, base > 0 {
            copy.ingredients = newIngredients.map { $0.scaled(by: Double(wanted) / Double(base)) }
        } else {
            copy.servings = recipeServings
            copy.ingredients = newIngredients
        }
        return copy
    }
}

/// One line of the merged shopping list.
nonisolated struct ShoppingItem: Equatable, Identifiable {
    /// Identifies the ingredient across recipes (name and kind of unit).
    var id: String
    var text: String

    /// The ingredient's name as the list compares it: lowercased, without accents and notes.
    var name: String {
        guard let separator = id.lastIndex(of: "|") else { return id }
        return String(id[..<separator])
    }
}
