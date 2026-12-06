import Foundation

/// Something a screen should do, requested from outside it
/// (menu commands, URL links, Shortcuts).
enum AppAction: Equatable {
    case newRecipe
    case importRecipe(address: String?)
    /// Choose a `.favoriterecipe` file to import.
    case importRecipeFile
    /// A `.favoriterecipe` file that was opened in the app (AirDrop, Messages, Files).
    case openRecipeFile(URL)
    /// Create a backup file of all data.
    case createBackup
    /// Choose a backup file and restore it.
    case restoreBackup

    /// The tab that handles the action.
    var tab: AppTab {
        switch self {
        case .newRecipe, .importRecipe, .importRecipeFile, .openRecipeFile: .recipes
        case .createBackup, .restoreBackup: .options
        }
    }
}
