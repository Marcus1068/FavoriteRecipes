import SwiftUI

/// Photo, name, category, rating and tags at the top of the reading view.
struct RecipeReadingHeader: View {
    let recipe: Recipe

    var body: some View {
        if let data = recipe.recipeImageData {
            Section {
                DownsampledImage(data: data, id: recipe.id.uuidString, maxPointSize: 600)
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 240)
                    .clipped()
                    .listRowInsets(EdgeInsets())
                    .macRecipeDrag(recipe)
                    .accessibilityLabel(Text(.recipePhoto))
            }
        }
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Label {
                    Text(recipe.category.localizedName)
                } icon: {
                    Text(recipe.category.icon)
                        .accessibilityHidden(true)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

                Text(recipe.displayName)
                    .font(.title.bold())
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("reading.title")

                if recipe.rating > 0 {
                    RatingStars(rating: recipe.rating)
                }

                if !recipe.tags.isEmpty {
                    FlowLayout(spacing: 6) {
                        ForEach(recipe.tags, id: \.self) { tag in
                            Text(tag)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(.fill.tertiary, in: .capsule)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(Text(.tags))
                    .accessibilityValue(Text(recipe.tags.formatted(.list(type: .and))))
                }
            }
            .padding(.vertical, 4)
        }
    }
}
