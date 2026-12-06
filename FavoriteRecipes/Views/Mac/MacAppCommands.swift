import SwiftUI

/// The Mac's "About FavoriteRecipes" and "Settings…" items in the app menu.
struct MacAppCommands: Commands {
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button(.aboutAppMenu) {
                openWindow(value: MacWindow.about)
            }
        }
        CommandGroup(replacing: .appSettings) {
            Button(.settingsMenu) {
                openWindow(value: MacWindow.settings)
            }
            .keyboardShortcut(",")
        }
    }
}
