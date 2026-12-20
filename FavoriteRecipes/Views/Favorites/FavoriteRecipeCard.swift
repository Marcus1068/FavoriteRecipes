import SwiftUI
import SwiftData

/// Small square card in the favorites strip; tap to read the recipe, long-press for options.
struct FavoriteRecipeCard: View {
    @Bindable var recipe: Recipe
    @State private var showDetail = false
    @State private var recipeToRead: Recipe?
    @State private var copyToEdit: Recipe?
    @State private var recipeToCook: Recipe?

    @ScaledMetric(relativeTo: .largeTitle) private var placeholderIconSize = 36
    @ScaledMetric private var regularSide = RecipesPageMetrics.favoriteSide
    @ScaledMetric private var compactSide = RecipesPageMetrics.compactFavoriteSide
    /// Smaller tiles where the page is short (the folded iPhone Duo), so Inspire Me stays on screen.
    @Environment(\.isRecipesPageCompact) private var isCompact
    private var side: CGFloat { isCompact ? compactSide : regularSide }

    var body: some View {
        Button { recipeToRead = recipe } label: {
            VStack(alignment: .leading, spacing: 6) {
                ZStack {
                    if let data = recipe.recipeImageData {
                        DownsampledImage(data: data, id: recipe.id.uuidString, maxPointSize: side)
                            .scaledToFill()
                            .frame(width: side, height: side)
                            .clipped()
                    } else {
                        recipe.category.color.opacity(0.25)
                        Text(recipe.category.icon)
                            .font(.system(size: placeholderIconSize))
                    }
                }
                .frame(width: side, height: side)
                .clipShape(.rect(cornerRadius: 16))
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(.red)
                        .font(.caption)
                        .padding(5)
                        .background(.ultraThinMaterial, in: .circle)
                        .padding(5)
                }
                .accessibilityHidden(true)

                Text(recipe.name.isEmpty ? String(localized: .untitled) : recipe.name)
                    .font(.caption.bold())
                    .lineLimit(1)
                    .frame(width: side, alignment: .leading)

                Text(recipe.category.localizedName)
                    .font(.caption)
                    .foregroundStyle(recipe.category.color)
                    .frame(width: side, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
        .hoverEffect(.lift)
        .macRecipeDrag(recipe)
        .accessibilityElement(children: .combine)
        .contextMenu {
            Button {
                withAnimation(.spring()) { recipe.isFavorite = false }
            } label: {
                Label(.removeFromFavorites, systemImage: "heart.slash")
            }
            Button { recipeToCook = recipe } label: {
                Label(.cookingMode, systemImage: "frying.pan")
            }
            Button { showDetail = true } label: {
                Label(.editRecipe, systemImage: "pencil")
            }
            Button { copyToEdit = recipe.duplicateDraft } label: {
                Label(.duplicate, systemImage: "plus.square.on.square")
            }
        }
        .sheet(item: $copyToEdit) { copy in
            RecipeDetailView(recipe: copy, isNew: true)
        }
        .cookingModeCover(item: $recipeToCook)
        .sheet(isPresented: $showDetail) {
            RecipeDetailView(recipe: recipe)
        }
        .recipeReadingSheet(item: $recipeToRead)
    }
}
