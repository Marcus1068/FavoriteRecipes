import Foundation

/// What to do with a link or file dragged into the recipes window.
nonisolated enum RecipeDrop {
    /// A web page is imported, a `.favoriterecipe` file opened for review; anything else is ignored.
    static func action(for url: URL) -> AppAction? {
        if url.isFileURL {
            return url.pathExtension.lowercased() == "favoriterecipe" ? .openRecipeFile(url) : nil
        }
        guard let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" else { return nil }
        return .importRecipe(address: url.absoluteString)
    }
}
