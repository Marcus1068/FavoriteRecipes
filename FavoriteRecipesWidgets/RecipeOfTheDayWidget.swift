import SwiftUI
import WidgetKit

/// A different recipe of the person's own every day, with its photo. Tapping it opens the recipe.
struct RecipeOfTheDayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.recipeOfTheDay, provider: RecipeOfTheDayProvider()) { entry in
            RecipeOfTheDayView(entry: entry)
        }
        .configurationDisplayName(Text(.recipeOfTheDay))
        .description(Text(.recipeOfTheDayDescription))
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}
