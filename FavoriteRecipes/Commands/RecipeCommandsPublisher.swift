import SwiftUI

/// Publishes a recipe for the Recipe menu and saves it as a file when the menu asks.
private struct RecipeCommandsPublisher: ViewModifier {
    let target: RecipeCommandTarget
    let isActive: Bool

    @State private var exportItem: RecipeFileExport?
    @State private var isExporting = false

    func body(content: Content) -> some View {
        var published = target
        published.export = {
            exportItem = RecipeFileExport(file: RecipeFile(target.recipe))
            isExporting = true
        }
        return content
            .focusedSceneValue(\.recipeCommandTarget, isActive ? published : nil)
            .fileExporter(
                isPresented: $isExporting,
                item: exportItem,
                contentTypes: [.favoriteRecipe],
                defaultFilename: target.recipe.displayName
            ) { _ in
                exportItem = nil
            }
    }
}

extension View {
    /// Makes `target` the recipe of the Recipe menu while `isActive`.
    func recipeCommands(_ target: RecipeCommandTarget, isActive: Bool = true) -> some View {
        modifier(RecipeCommandsPublisher(target: target, isActive: isActive))
    }
}
