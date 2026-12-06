import SwiftUI
import SwiftData

/// Recipes as a grid of photo cards, the Mac's alternative to the carousel.
///
/// A click selects a recipe for the Recipe menu, a double click opens it.
struct RecipeGridView: View {
    let recipes: [Recipe]
    let inspirationCandidates: [Recipe]
    let onPick: (Recipe) -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(UndoDeleteModel.self) private var undoDelete
    @Environment(AppNavigation.self) private var navigation
    @State private var selectedID: Recipe.ID?
    @State private var recipeToRead: Recipe?
    @State private var recipeToEdit: Recipe?
    @State private var copyToEdit: Recipe?
    @State private var recipeToCook: Recipe?
    @State private var recipeToDelete: Recipe?

    private var selectedRecipe: Recipe? {
        recipes.first { $0.id == selectedID }
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 200), spacing: 16)], spacing: 16) {
                ForEach(recipes) { recipe in
                    RecipeGridCard(recipe: recipe, isSelected: recipe.id == selectedID)
                        // Two tap gestures, because the number of taps matters here.
                        .onTapGesture(count: 2) {
                            selectedID = recipe.id
                            recipeToRead = recipe
                        }
                        .onTapGesture { selectedID = recipe.id }
                        .accessibilityAction { recipeToRead = recipe }
                        .contextMenu {
                            RecipeActionsMenu(
                                recipe: recipe,
                                onCook: { recipeToCook = recipe },
                                onEdit: { recipeToEdit = recipe },
                                onDuplicate: { copyToEdit = recipe.duplicateDraft },
                                onDelete: { recipeToDelete = recipe }
                            )
                        }
                        .macRecipeDrag(recipe)
                }
            }
            .padding()
        }
        .flashesScrollBarsOnMac()
        .safeAreaInset(edge: .bottom) {
            InspireMeButton(candidates: inspirationCandidates, current: selectedRecipe) { recipe in
                selectedID = recipe.id
                onPick(recipe)
            }
            .padding(.bottom)
        }
        .recipeReadingSheet(item: $recipeToRead)
        .sheet(item: $recipeToEdit) { recipe in
            RecipeDetailView(recipe: recipe)
        }
        .sheet(item: $copyToEdit) { copy in
            RecipeDetailView(recipe: copy, isNew: true)
        }
        .cookingModeCover(item: $recipeToCook)
        .confirmDeletion(of: $recipeToDelete) { recipe in
            if recipe.id == selectedID { selectedID = nil }
            undoDelete.delete(recipe, from: modelContext)
        }
        .modifier(CenterCardCommands(
            recipe: selectedRecipe,
            isActive: navigation.canPresent && navigation.selectedTab == .recipes,
            recipeToRead: $recipeToRead,
            recipeToEdit: $recipeToEdit,
            recipeToCook: $recipeToCook,
            recipeToDelete: $recipeToDelete
        ))
    }
}
