import SwiftUI

/// Servings and times, only those that are known.
struct RecipeReadingFacts: View {
    let recipe: Recipe

    var body: some View {
        Section {
            if let servings = recipe.servings {
                LabeledContent(.servings) {
                    Text(servings, format: .number)
                }
            }
            if let prep = recipe.prepMinutes {
                LabeledContent(.prepTime) {
                    DurationText(minutes: prep)
                }
            }
            if let cook = recipe.cookMinutes {
                LabeledContent(.cookTime) {
                    DurationText(minutes: cook)
                }
            }
        }
    }
}
