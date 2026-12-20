import Foundation

/// What the widgets show, written by the app whenever recipes or the shopping list change.
/// This file is part of both the app and the widget extension.
nonisolated struct WidgetSnapshot: Codable, Equatable, Sendable {
    var recipes: [WidgetRecipe] = []
    var shopping: [WidgetShoppingItem] = []

    /// The snapshot the app last wrote; empty before the first one.
    static func load(from url: URL? = WidgetStorage.snapshotURL) -> WidgetSnapshot {
        guard let url, let data = try? Data(contentsOf: url),
              let snapshot = try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
        else { return WidgetSnapshot() }
        return snapshot
    }

    func save(to url: URL? = WidgetStorage.snapshotURL) {
        guard let url, let data = try? JSONEncoder().encode(self) else { return }
        try? data.write(to: url, options: .atomic)
    }

    /// Ticks or unticks an item, as the shopping list widget does before the app knows.
    mutating func setChecked(_ isChecked: Bool, itemID: String) {
        guard let index = shopping.firstIndex(where: { $0.id == itemID }) else { return }
        shopping[index].isChecked = isChecked
    }
}
