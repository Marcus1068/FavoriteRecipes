import Foundation

/// An item of the shopping list as the widget shows it. This file is part of both the app and the
/// widget extension.
nonisolated struct WidgetShoppingItem: Codable, Equatable, Identifiable, Sendable {
    /// The shopping list's id for the item, so a tick in the widget reaches the app.
    var id: String
    var text: String
    var isChecked: Bool
}
