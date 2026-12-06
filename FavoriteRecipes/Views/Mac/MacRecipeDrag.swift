import SwiftUI

extension View {
    /// On the Mac, the recipe can be dragged out as a `.favoriterecipe` file, e.g. to the desktop
    /// or into Mail. iPhone and iPad keep their long-press menu as it is.
    func macRecipeDrag(_ recipe: Recipe) -> some View {
        #if targetEnvironment(macCatalyst)
        draggable(RecipeFileExport(file: RecipeFile(recipe)))
        #else
        self
        #endif
    }
}
