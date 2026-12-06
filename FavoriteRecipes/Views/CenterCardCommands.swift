import SwiftUI

/// Makes the carousel's centre card, or the recipe selected in the grid, the recipe of the Recipe menu.
struct CenterCardCommands: ViewModifier {
    let recipe: Recipe?
    let isActive: Bool
    @Binding var recipeToRead: Recipe?
    @Binding var recipeToEdit: Recipe?
    @Binding var recipeToCook: Recipe?
    @Binding var recipeToDelete: Recipe?

    func body(content: Content) -> some View {
        if let recipe {
            content.recipeCommands(RecipeCommandTarget(
                recipe: recipe,
                open: { recipeToRead = recipe },
                edit: { recipeToEdit = recipe },
                cook: { recipeToCook = recipe },
                delete: { recipeToDelete = recipe }
            ), isActive: isActive)
        } else {
            content
        }
    }
}
