import SwiftUI
import WidgetKit

@main
struct FavoriteRecipesWidgetsBundle: WidgetBundle {
    var body: some Widget {
        RecipeOfTheDayWidget()
        ShoppingListWidget()
        TimerLiveActivity()
    }
}
