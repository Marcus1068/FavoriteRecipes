import SwiftUI

/// The context menu of a recipe in the list or grid.
struct RecipeActionsMenu: View {
    @Bindable var recipe: Recipe
    let onCook: () -> Void
    let onEdit: () -> Void
    let onDuplicate: () -> Void
    let onDelete: () -> Void

    @Environment(ShoppingStore.self) private var shoppingStore

    var body: some View {
        Button(
            recipe.isFavorite ? .removeFromFavorites : .addToFavorites,
            systemImage: recipe.isFavorite ? "heart.slash" : "heart"
        ) { recipe.isFavorite.toggle() }
        Button(.cookingMode, systemImage: "frying.pan", action: onCook)
        Button(.addToShoppingList, systemImage: "cart.badge.plus") {
            shoppingStore.add(recipe.shoppingRecipe)
        }
        Button(.editRecipe, systemImage: "pencil", action: onEdit)
        Button(.duplicate, systemImage: "plus.square.on.square", action: onDuplicate)
        Divider()
        Button(.deleteRecipe, systemImage: "trash", role: .destructive, action: onDelete)
    }
}
