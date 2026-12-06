import SwiftUI

/// "My Recipes" with the recipe count below it, for the Mac.
///
/// The Mac Catalyst navigation bar doesn't show `navigationSubtitle`, so on the Mac the
/// title and the count are drawn together as the bar's principal item.
struct RecipesTitle: View {
    let summary: RecipeCountSummary

    var body: some View {
        VStack(spacing: 0) {
            Text(.myRecipes)
                .font(.headline)
            if summary != .none {
                summary.text
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
