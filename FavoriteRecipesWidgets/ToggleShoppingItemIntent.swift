import AppIntents
import WidgetKit

/// Ticks an item in the shopping list widget. The widget shows the tick at once; the app takes it
/// over the next time it opens, and from there it reaches the person's other devices.
struct ToggleShoppingItemIntent: AppIntent {
    static let title: LocalizedStringResource = "Tick Item"
    static let isDiscoverable = false

    @Parameter(title: "Item")
    var itemID: String

    init() {}

    init(itemID: String) {
        self.itemID = itemID
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        var snapshot = WidgetSnapshot.load()
        let isChecked = !(snapshot.shopping.first { $0.id == itemID }?.isChecked ?? false)
        snapshot.setChecked(isChecked, itemID: itemID)
        snapshot.save()
        WidgetShoppingTicks().record(isChecked, itemID: itemID)
        return .result()
    }
}
