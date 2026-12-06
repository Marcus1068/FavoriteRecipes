import SwiftUI

/// The Recipe menu: everything that can be done with the recipe in the key window.
/// On iPad the same items and shortcuts appear in the menu shown by holding ⌘.
struct RecipeMenuCommands: Commands {
    let shoppingStore: ShoppingStore

    @FocusedValue(\.recipeCommandTarget) private var target
    @FocusedValue(\.recipesScreen) private var screen
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandMenu(.recipeMenu) {
            Button(.openRecipe, systemImage: "book") { target?.open?() }
                .keyboardShortcut(.downArrow)
                .disabled(target?.open == nil)
            #if targetEnvironment(macCatalyst)
            Button(.openInNewWindow, systemImage: "macwindow.badge.plus") {
                if let target { openWindow(value: MacWindow.recipe(target.recipe.id)) }
            }
            .keyboardShortcut("o", modifiers: [.command, .option])
            .disabled(target == nil)
            #endif

            Divider()

            Button(.editRecipe, systemImage: "pencil") { target?.edit() }
                .keyboardShortcut("e")
                .disabled(target == nil)
            Button(.cookingMode, systemImage: "frying.pan") { target?.cook() }
                .keyboardShortcut("k")
                .disabled(target == nil)

            Divider()

            Button(
                target?.recipe.isFavorite == true ? .removeFromFavorites : .addToFavorites,
                systemImage: target?.recipe.isFavorite == true ? "heart.slash" : "heart"
            ) {
                target?.recipe.isFavorite.toggle()
            }
            .keyboardShortcut("l")
            .disabled(target == nil)
            Button(.addToShoppingList, systemImage: "cart.badge.plus") {
                if let recipe = target?.recipe { shoppingStore.add(recipe.shoppingRecipe) }
            }
            .keyboardShortcut("l", modifiers: [.command, .shift])
            .disabled(target == nil)

            Divider()

            Button(.deleteRecipe, systemImage: "trash", role: .destructive) { target?.delete?() }
                .keyboardShortcut(.delete)
                // ⌘⌫ also deletes text in the search field.
                .disabled(target?.delete == nil || screen?.isSearchFocused == true)
        }
    }
}
