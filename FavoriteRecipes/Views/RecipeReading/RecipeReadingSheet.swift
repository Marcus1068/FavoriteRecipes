import SwiftUI

/// Presents `RecipeReadingView` and keeps its scroll position, which the view itself loses when
/// the system rebuilds it (folding or unfolding the iPhone Duo).
private struct RecipeReadingSheet: ViewModifier {
    @Binding var recipe: Recipe?
    @State private var scrollAnchor: ReadingAnchor?

    func body(content: Content) -> some View {
        content
            .sheet(item: $recipe) { recipe in
                RecipeReadingView(recipe: recipe, scrollAnchor: $scrollAnchor)
            }
            // A newly opened recipe starts at the top.
            .onChange(of: recipe) { scrollAnchor = nil }
    }
}

extension View {
    /// Shows the recipe to read while `recipe` is set.
    func recipeReadingSheet(item recipe: Binding<Recipe?>) -> some View {
        modifier(RecipeReadingSheet(recipe: recipe))
    }
}
