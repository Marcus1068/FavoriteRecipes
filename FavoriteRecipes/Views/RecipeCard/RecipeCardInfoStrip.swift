import SwiftUI

/// Name, category, Share and Edit at the bottom of a recipe card.
struct RecipeCardInfoStrip: View {
    @Bindable var recipe: Recipe
    let onEdit: () -> Void
    let onCook: () -> Void
    let onDuplicate: () -> Void
    let onDelete: (() -> Void)?
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 3) {
                    Label(recipe.category.localizedName, systemImage: "tag.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                    Text(recipe.displayName)
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }
                // Taps go through to the card behind it, which opens the recipe.
                .allowsHitTesting(false)
                .accessibilityElement(children: .combine)
                .accessibilityValue(recipe.isFavorite ? Text(.favorite) : Text(verbatim: ""))
                .accessibilityHint(Text(.openRecipeHint))
                .accessibilityAction(.default, onOpen)
                .accessibilityAction(named: recipe.isFavorite ? Text(.removeFromFavorites) : Text(.addToFavorites)) {
                    recipe.isFavorite.toggle()
                }
                .accessibilityAction(named: Text(.editRecipe), onEdit)
                .accessibilityAction(named: Text(.cookingMode), onCook)
                .accessibilityAction(named: Text(.duplicate), onDuplicate)
                .accessibilityActions {
                    if let onDelete {
                        Button(.deleteRecipe, role: .destructive, action: onDelete)
                    }
                }

                Spacer()

                Text(recipe.category.icon)
                    .font(.largeTitle)
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)
            }

            HStack(spacing: 10) {
                // Share — name, ingredients, preparation, notes and source as text.
                RecipeShareButton(recipe: recipe)
                    .buttonStyle(.plain)

                Spacer()

                Button(.cookingMode, systemImage: "frying.pan", action: onCook)
                    .accessibilityIdentifier("card.cook")
                    .help(Text(.cookingMode))
                    .labelStyle(.iconOnly)
                    .font(.subheadline.weight(.semibold))
                    .padding(9)
                    .background { Circle().fill(.ultraThinMaterial).environment(\.colorScheme, .dark) }
                    .foregroundStyle(.white)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
                    .buttonStyle(.plain)

                Button(.editRecipe, systemImage: "pencil", action: onEdit)
                    .accessibilityIdentifier("card.edit")
                    .help(Text(.editRecipe))
                    .labelStyle(.iconOnly)
                    .font(.subheadline.weight(.semibold))
                    .padding(9)
                    .background { Circle().fill(.ultraThinMaterial).environment(\.colorScheme, .dark) }
                    .foregroundStyle(.white)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
                    .buttonStyle(.plain)
            }
        }
        .padding(16)
        // Dark enough behind the category line at the top, so white text stays readable on light photos.
        .background(
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .black.opacity(0.55), location: 0.3),
                    .init(color: .black.opacity(0.80), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        )
    }
}
