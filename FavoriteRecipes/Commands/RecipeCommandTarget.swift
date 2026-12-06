import Foundation

/// The recipe the Recipe menu acts on in the key window, with what the screen showing it can do.
///
/// The centre card of the carousel and an open recipe publish one; actions that screen
/// can't perform are `nil`, and their menu items are disabled.
struct RecipeCommandTarget {
    let recipe: Recipe
    /// Opens the recipe to read.
    let open: (() -> Void)?
    let edit: () -> Void
    let cook: () -> Void
    /// Asks to delete the recipe (with confirmation).
    let delete: (() -> Void)?
    /// Saves the recipe as a `.favoriterecipe` file; set by `recipeCommands(_:isActive:)`.
    var export: () -> Void = {}
}
