import SwiftUI

extension FocusedValues {
    /// The recipe the Recipe menu acts on.
    @Entry var recipeCommandTarget: RecipeCommandTarget?
    /// Sort order and category of the recipes screen, for the View menu.
    @Entry var recipeFilter: Binding<RecipeFilter>?
    /// The recipes screen's search, for the View menu.
    @Entry var recipesScreen: RecipesScreenCommands?
}
