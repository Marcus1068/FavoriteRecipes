import SwiftUI

/// The content of one of the Mac's extra windows, in the window's size.
struct MacWindowContent: View {
    let window: MacWindow

    var body: some View {
        Group {
            switch window {
            case .settings:         MacSettingsWindow()
            case .about:            AboutView()
            case .recipe(let id):   MacRecipeWindow(recipeID: id, isCooking: false)
            case .cooking(let id):  MacRecipeWindow(recipeID: id, isCooking: true)
            }
        }
        .measuresSheetHeightLimit()
        #if targetEnvironment(macCatalyst)
        .background(MacWindowSizer(size: window.size, minimumSize: window.minimumSize))
        #endif
    }
}
