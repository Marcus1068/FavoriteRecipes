import Foundation

/// How well a recipe fits the ingredients the person has.
struct PantryMatch: Identifiable, Equatable {
    let recipe: PantryRecipe
    /// How many of the recipe's ingredients the person has, not counting the basics.
    let availableCount: Int
    /// The ingredients still to buy, as in the recipe.
    let missing: [Ingredient]

    var id: UUID { recipe.id }

    /// The missing ingredients by name, without amounts and notes ("Burrata, Basilikum").
    var missingNames: [String] {
        missing.map { PantryMatcher.displayName(of: $0) }
    }
}
