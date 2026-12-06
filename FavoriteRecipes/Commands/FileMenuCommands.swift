import SwiftUI

/// New recipe, imports, export, backup and printing in the File menu.
struct FileMenuCommands: Commands {
    let navigation: AppNavigation

    @FocusedValue(\.recipeCommandTarget) private var target

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button(.newRecipeMenu, systemImage: "square.and.pencil") {
                navigation.request(.newRecipe)
            }
            .keyboardShortcut("n")
            Button(.importFromWeb, systemImage: "globe") {
                navigation.request(.importRecipe(address: nil))
            }
            .keyboardShortcut("i")
            Button(.importFromFileMenu, systemImage: "doc.badge.arrow.up") {
                navigation.request(.importRecipeFile)
            }
            .keyboardShortcut("o")
        }
        CommandGroup(after: .importExport) {
            Button(.exportRecipeMenu, systemImage: "square.and.arrow.up") { target?.export() }
                .keyboardShortcut("e", modifiers: [.command, .shift])
                .disabled(target == nil)
            Divider()
            Button(.createBackupMenu, systemImage: "archivebox") {
                navigation.request(.createBackup)
            }
            Button(.restoreBackupMenu, systemImage: "clock.arrow.circlepath") {
                navigation.request(.restoreBackup)
            }
        }
        CommandGroup(replacing: .printItem) {
            Button(.printMenu, systemImage: "printer") {
                if let recipe = target?.recipe { RecipePrinter.print(recipe) }
            }
            .keyboardShortcut("p")
            .disabled(target == nil)
        }
    }
}
