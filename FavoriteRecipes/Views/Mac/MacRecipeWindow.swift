import SwiftUI
import SwiftData

/// A recipe to read, or its cooking mode, in a Mac window of its own.
struct MacRecipeWindow: View {
    let isCooking: Bool
    @Query private var matches: [Recipe]

    init(recipeID: UUID, isCooking: Bool) {
        self.isCooking = isCooking
        _matches = Query(filter: #Predicate<Recipe> { $0.id == recipeID })
    }

    var body: some View {
        if let recipe = matches.first {
            if isCooking {
                CookingModeView(recipe: recipe, isInWindow: true)
            } else {
                RecipeReadingView(recipe: recipe, scrollAnchor: .constant(nil), isInWindow: true)
            }
        } else {
            // The recipe was deleted, here or on another device.
            ContentUnavailableView(.recipeUnavailableTitle, systemImage: "fork.knife")
        }
    }
}
