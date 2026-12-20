import SwiftUI
import WidgetKit

/// The shopping list on the Home Screen, to tick items without opening the app.
struct ShoppingListWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.shoppingList, provider: ShoppingListProvider()) { entry in
            ShoppingListWidgetView(entry: entry)
        }
        .configurationDisplayName(Text(.shoppingListWidget))
        .description(Text(.shoppingListWidgetDescription))
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
