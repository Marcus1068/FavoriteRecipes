import SwiftUI

/// The Share capsule on a recipe card: share as text or as a recipe file.
struct RecipeShareButton: View {
    let recipe: Recipe

    var body: some View {
        Menu {
            RecipeShareLinks(recipe: recipe)
        } label: {
            RecipeShareLabel()
        }
        .accessibilityLabel(Text(.share))
        .accessibilityIdentifier("card.share")
        .help(Text(.share))
    }
}
