import Foundation

/// Items ticked or unticked in the shopping list widget, kept until the app takes them over.
/// This file is part of both the app and the widget extension.
nonisolated struct WidgetShoppingTicks {
    private let defaults: UserDefaults?
    private let key = "widgetShoppingTicks"

    init(defaults: UserDefaults? = WidgetStorage.defaults) {
        self.defaults = defaults
    }

    /// Notes a tick from the widget; a later tick of the same item replaces it.
    func record(_ isChecked: Bool, itemID: String) {
        var ticks = pending
        ticks[itemID] = isChecked
        defaults?.set(ticks, forKey: key)
    }

    /// The ticks the app has not taken over yet, by item id.
    var pending: [String: Bool] {
        defaults?.dictionary(forKey: key) as? [String: Bool] ?? [:]
    }

    /// Returns the pending ticks once and forgets them.
    func take() -> [String: Bool] {
        let ticks = pending
        if !ticks.isEmpty { defaults?.removeObject(forKey: key) }
        return ticks
    }
}
