import Foundation

/// The Mac's extra windows besides the main window. Each opens at most once:
/// `openWindow(value:)` brings an open window to the front instead of opening another.
nonisolated enum MacWindow: Codable, Hashable {
    /// Options, shown as the Settings window (⌘,).
    case settings
    /// "About FavoriteRecipes" from the app menu.
    case about
    /// A recipe to read, in a window of its own.
    case recipe(UUID)
    /// Cooking mode for a recipe, in a window next to the recipe.
    case cooking(UUID)

    /// The window's size when it opens, in points.
    var size: CGSize {
        switch self {
        case .settings: CGSize(width: 560, height: 720)
        case .about:    CGSize(width: 460, height: 600)
        case .recipe:   CGSize(width: 620, height: 820)
        case .cooking:  CGSize(width: 1000, height: 720)
        }
    }

    /// The smallest size of a window the user can resize, or `nil` for a fixed size.
    var minimumSize: CGSize? {
        switch self {
        case .settings, .about: nil
        case .recipe:           CGSize(width: 440, height: 520)
        case .cooking:          CGSize(width: 700, height: 520)
        }
    }
}
