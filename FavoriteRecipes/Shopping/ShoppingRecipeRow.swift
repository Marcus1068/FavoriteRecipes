import SwiftUI

/// A recipe on the shopping list, with the servings it was added for.
struct ShoppingRecipeRow: View {
    let recipe: ShoppingRecipe

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if recipe.isManual {
                // Named in the current language, whichever language it was created in. The pencil
                // matches the one on the items typed in by hand.
                Label {
                    Text(.shoppingOwnItems)
                } icon: {
                    Image(systemName: "pencil")
                        .foregroundStyle(.orange)
                }
                .labelStyle(.titleAndIcon)
            } else {
                Text(recipe.title)
            }
            if let servings = recipe.servings {
                Text(.shoppingForServings(servings))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("shoppingRecipe")
    }
}
