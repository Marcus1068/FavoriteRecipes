import SwiftUI

/// The app-wide models, and the window's sheet height limit, read where they are in the
/// environment so they can be handed on.
///
/// On the Mac, a sheet presented from another sheet (the editor over an open recipe) didn't
/// receive them and crashed on its first lookup, so such sheets get them explicitly.
struct AppModels: DynamicProperty {
    @Environment(AppNavigation.self) fileprivate var navigation
    @Environment(UndoDeleteModel.self) fileprivate var undoDelete
    @Environment(ShoppingStore.self) fileprivate var shoppingStore
    @Environment(TimerCenter.self) fileprivate var timerCenter
    @Environment(CloudSyncMonitor.self) fileprivate var cloudSync
    @Environment(\.sheetHeightLimit) fileprivate var sheetHeightLimit
}

extension View {
    /// Puts the app-wide models into this view's environment.
    func environment(_ models: AppModels) -> some View {
        environment(models.navigation)
            .environment(models.undoDelete)
            .environment(models.shoppingStore)
            .environment(models.timerCenter)
            .environment(models.cloudSync)
            .environment(\.sheetHeightLimit, models.sheetHeightLimit)
    }
}
