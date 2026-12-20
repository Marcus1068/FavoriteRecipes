import Foundation

/// Where the app leaves the data its widgets show: a folder shared through the app group.
/// This file is part of both the app and the widget extension.
nonisolated enum WidgetStorage {
    static let appGroup = "group.de.marcus-deuss.FavoriteRecipes"

    /// The shared folder; `nil` where the app group isn't set up, such as on the Mac.
    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)
    }

    /// The recipes and the shopping list as the widgets show them.
    static var snapshotURL: URL? {
        containerURL?.appending(path: "WidgetSnapshot.json")
    }

    /// The small recipe photos for the widgets.
    static var imagesURL: URL? {
        containerURL?.appending(path: "WidgetImages", directoryHint: .isDirectory)
    }

    static func imageURL(for recipeID: UUID) -> URL? {
        imagesURL?.appending(path: recipeID.uuidString + ".jpg")
    }

    /// Settings shared with the widgets, such as items ticked in the shopping list widget.
    static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroup)
    }
}
