import WidgetKit

/// Reads the shopping list the app wrote. The app reloads the widget whenever the list changes,
/// so the timeline doesn't refresh on its own.
struct ShoppingListProvider: TimelineProvider {
    func placeholder(in context: Context) -> ShoppingListEntry {
        ShoppingListEntry(date: .now, items: [
            WidgetShoppingItem(id: "1", text: "500 g Mehl", isChecked: false),
            WidgetShoppingItem(id: "2", text: "2 Burrata", isChecked: false),
            WidgetShoppingItem(id: "3", text: "200 g Kirschtomaten", isChecked: false)
        ])
    }

    func getSnapshot(in context: Context, completion: @escaping (ShoppingListEntry) -> Void) {
        let items = WidgetSnapshot.load().shopping
        completion(items.isEmpty && context.isPreview ? placeholder(in: context) : ShoppingListEntry(date: .now, items: items))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ShoppingListEntry>) -> Void) {
        let entry = ShoppingListEntry(date: .now, items: WidgetSnapshot.load().shopping)
        completion(Timeline(entries: [entry], policy: .never))
    }
}
