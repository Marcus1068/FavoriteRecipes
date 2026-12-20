import Foundation

/// The kinds of the app's widgets, so the app can ask a single one to reload.
/// This file is part of both the app and the widget extension.
nonisolated enum WidgetKind {
    static let recipeOfTheDay = "RecipeOfTheDay"
    static let shoppingList = "ShoppingList"
}
