import SwiftUI
import WidgetKit

/// The recipe of the day: its photo fills the widget, with the title on top.
struct RecipeOfTheDayView: View {
    let entry: RecipeOfTheDayEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if let recipe = entry.recipe {
            VStack(alignment: .leading, spacing: 2) {
                Spacer(minLength: 0)
                Text(.recipeOfTheDay)
                    .font(.caption2)
                    .bold()
                    .textCase(.uppercase)
                    .foregroundStyle(.white.opacity(0.85))
                Text(verbatim: "\(recipe.emoji) \(recipe.title)")
                    .font(family == .systemSmall ? .headline : .title3)
                    .bold()
                    .foregroundStyle(.white)
                    .lineLimit(family == .systemSmall ? 3 : 2)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            // The photo reaches the edges; the text keeps the usual margins.
            .padding()
            .containerBackground(for: .widget) {
                RecipeOfTheDayBackground(image: entry.image, emoji: recipe.emoji)
            }
            .widgetURL(WidgetLink.recipe(recipe.id).url)
        } else {
            VStack(spacing: 6) {
                Image(systemName: "fork.knife")
                    .font(.title2)
                    .foregroundStyle(.tint)
                Text(.recipeOfTheDayEmpty)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .containerBackground(.fill.tertiary, for: .widget)
        }
    }
}
