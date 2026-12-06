import Foundation

/// The Mac's extra windows besides the main window. Each opens at most once:
/// `openWindow(value:)` brings an open window to the front instead of opening another.
nonisolated enum MacWindow: String, Codable, Hashable {
    /// Options, shown as the Settings window (⌘,).
    case settings
    /// "About FavoriteRecipes" from the app menu.
    case about

    /// The fixed window size, in points.
    var size: CGSize {
        switch self {
        case .settings: CGSize(width: 560, height: 720)
        case .about:    CGSize(width: 460, height: 600)
        }
    }
}
