import SwiftUI

/// Favorite, shopping list and sharing for the recipe being read.
struct RecipeReadingMenu: View {
    @Bindable var recipe: Recipe

    @Environment(ShoppingStore.self) private var shoppingStore

    var body: some View {
        Menu {
            Button(
                recipe.isFavorite ? .removeFromFavorites : .addToFavorites,
                systemImage: recipe.isFavorite ? "heart.slash" : "heart"
            ) {
                recipe.isFavorite.toggle()
            }
            .accessibilityIdentifier("reading.favorite")

            Button(.addToShoppingList, systemImage: "cart.badge.plus") {
                shoppingStore.add(recipe.shoppingRecipe)
            }
            .accessibilityIdentifier("reading.shopping")

            Section {
                RecipeShareLinks(recipe: recipe)
                Button(.printRecipe, systemImage: "printer") {
                    RecipePrinter.print(recipe)
                }
                .accessibilityIdentifier("reading.print")
            }
        } label: {
            Label(.moreActions, systemImage: "ellipsis")
        }
        .accessibilityIdentifier("reading.menu")
        .help(Text(.moreActions))
    }
}
