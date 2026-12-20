import UIKit
import WidgetKit

/// The recipe of one day, with its photo; no recipe before the app has written any.
struct RecipeOfTheDayEntry: TimelineEntry {
    let date: Date
    let recipe: WidgetRecipe?
    let image: UIImage?
}
