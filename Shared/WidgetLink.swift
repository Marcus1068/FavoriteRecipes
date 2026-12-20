import Foundation

/// The links the widgets open: `favoriterecipes://recipe/<id>` and `favoriterecipes://shopping`.
/// This file is part of both the app and the widget extension.
nonisolated enum WidgetLink: Equatable {
    case recipe(UUID)
    case shoppingList

    private static let scheme = "favoriterecipes"

    var url: URL {
        var components = URLComponents()
        components.scheme = Self.scheme
        switch self {
        case .recipe(let id):
            components.host = "recipe"
            components.path = "/" + id.uuidString
        case .shoppingList:
            components.host = "shopping"
        }
        return components.url ?? URL(filePath: "/")
    }

    /// The widget link in a URL, or `nil` if the URL is something else.
    init?(_ url: URL) {
        guard url.scheme?.lowercased() == Self.scheme else { return nil }
        switch url.host()?.lowercased() {
        case "recipe":
            guard let id = UUID(uuidString: url.lastPathComponent) else { return nil }
            self = .recipe(id)
        case "shopping":
            self = .shoppingList
        default:
            return nil
        }
    }
}
