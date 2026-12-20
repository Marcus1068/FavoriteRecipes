import UIKit
import WidgetKit

/// Shows the recipe of the day and changes to the next one at midnight.
struct RecipeOfTheDayProvider: TimelineProvider {
    func placeholder(in context: Context) -> RecipeOfTheDayEntry {
        RecipeOfTheDayEntry(
            date: .now, recipe: WidgetRecipe(id: UUID(), title: "Pizza Margherita", emoji: "🍕", imageSize: nil), image: nil
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (RecipeOfTheDayEntry) -> Void) {
        completion(entry(on: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RecipeOfTheDayEntry>) -> Void) {
        let now = Date.now
        let entry = entry(on: now)
        completion(Timeline(entries: [entry], policy: .after(RecipeOfTheDay.nextChange(after: now))))
    }

    private func entry(on date: Date) -> RecipeOfTheDayEntry {
        let recipe = RecipeOfTheDay.recipe(in: WidgetSnapshot.load().recipes, on: date)
        let image = recipe.flatMap { WidgetStorage.imageURL(for: $0.id) }
            .flatMap { UIImage(contentsOfFile: $0.path(percentEncoded: false)) }
        return RecipeOfTheDayEntry(date: date, recipe: recipe, image: image)
    }
}
