import SwiftUI

extension View {
    /// Presents cooking mode for the bound recipe: full screen on iPhone and iPad, in a window
    /// of its own on the Mac, so the recipe stays visible beside it.
    func cookingModeCover(item recipe: Binding<Recipe?>) -> some View {
        #if targetEnvironment(macCatalyst)
        modifier(CookingWindowOpener(recipe: recipe))
        #else
        fullScreenCover(item: recipe) { recipe in
            CookingModeView(recipe: recipe)
        }
        #endif
    }
}

#if targetEnvironment(macCatalyst)
/// Opens the cooking window for the bound recipe and resets the binding.
private struct CookingWindowOpener: ViewModifier {
    @Binding var recipe: Recipe?
    @Environment(\.openWindow) private var openWindow

    func body(content: Content) -> some View {
        content.onChange(of: recipe, initial: true) {
            guard let recipe else { return }
            openWindow(value: MacWindow.cooking(recipe.id))
            self.recipe = nil
        }
    }
}
#endif
