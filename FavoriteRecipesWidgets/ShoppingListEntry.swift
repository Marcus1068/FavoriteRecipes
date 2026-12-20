import WidgetKit

/// The shopping list at one moment.
struct ShoppingListEntry: TimelineEntry {
    let date: Date
    let items: [WidgetShoppingItem]

    /// The items still to buy.
    var openItems: [WidgetShoppingItem] { items.filter { !$0.isChecked } }
}
