import SwiftUI

/// One recipe in the grid: photo, name and category, outlined while selected.
struct RecipeGridCard: View {
    let recipe: Recipe
    let isSelected: Bool

    @ScaledMetric(relativeTo: .largeTitle) private var placeholderIconSize = 56

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Color.clear
                .aspectRatio(4 / 3, contentMode: .fit)
                .overlay { photo }
                .clipShape(.rect(cornerRadius: 14))
                .overlay(alignment: .topTrailing) {
                    if recipe.isFavorite {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.red)
                            .font(.caption)
                            .padding(6)
                            .background(.ultraThinMaterial, in: .circle)
                            .padding(8)
                            .accessibilityHidden(true)
                    }
                }

            Text(recipe.displayName)
                .font(.headline)
                .lineLimit(1)
            Text(verbatim: "\(recipe.category.icon) \(String(localized: recipe.category.localizedName))")
                .font(.subheadline)
                .foregroundStyle(recipe.category.color)
                .lineLimit(1)
        }
        .padding(8)
        .background(isSelected ? Color.accentColor.opacity(0.18) : .clear, in: .rect(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(Color.accentColor, lineWidth: 2)
                .opacity(isSelected ? 1 : 0)
        }
        .contentShape(.rect(cornerRadius: 20))
        .hoverEffect(.highlight)
        .accessibilityElement(children: .combine)
        .accessibilityValue(recipe.isFavorite ? Text(.favorite) : Text(verbatim: ""))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    @ViewBuilder
    private var photo: some View {
        if let data = recipe.recipeImageData {
            DownsampledImage(data: data, id: recipe.id.uuidString, maxPointSize: 400)
                .scaledToFill()
                .accessibilityHidden(true)
        } else {
            LinearGradient(
                colors: [recipe.category.color.opacity(0.85), recipe.category.color.opacity(0.40)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay {
                Text(recipe.category.icon)
                    .font(.system(size: placeholderIconSize))
                    .opacity(0.5)
            }
            .accessibilityHidden(true)
        }
    }
}
