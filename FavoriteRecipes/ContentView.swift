import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(AppNavigation.self) private var navigation
    @Environment(UndoDeleteModel.self) private var undoDelete
    @Environment(TimerCenter.self) private var timerCenter
    @Environment(ShoppingStore.self) private var shoppingStore
    @Environment(\.modelContext) private var modelContext
    @Query private var recipes: [Recipe]
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    /// Lives here, not in the Options tab: a tab that is not shown is detached from the window,
    /// and on the Mac a file dialog presented from it left later sheets unable to close.
    @State private var backup = BackupModel()

    var body: some View {
        @Bindable var navigation = navigation
        TabView(selection: $navigation.selectedTab) {
            Tab(.recipes, systemImage: "fork.knife", value: AppTab.recipes) {
                RecipesView()
            }
            .badge(MacSidebarBadge.count(recipes.count))
            Tab(.shopping, systemImage: "cart", value: AppTab.shopping) {
                ShoppingListView()
            }
            #if !targetEnvironment(macCatalyst)
            Tab(.options, systemImage: "gear", value: AppTab.options) {
                OptionsView()
            }
            Tab(.about, systemImage: "info.circle", value: AppTab.about) {
                AboutView()
            }
            #endif
        }
        .macSidebar()
        .measuresSheetHeightLimit()
        .showcaseMacWindow()
        .environment(backup)
        .backupPresentations(backup)
        // Short notices sit above the tab bar, where they cover no toolbar buttons.
        .tabViewBottomAccessory(isEnabled: undoDelete.canUndo || shoppingStore.lastAddedTitle != nil) {
            if undoDelete.canUndo {
                UndoDeleteBanner(model: undoDelete)
            } else {
                ShoppingAddedBanner(store: shoppingStore)
            }
        }
        .sheet(isPresented: $navigation.isShowingOnboarding) {
            hasSeenOnboarding = true
        } content: {
            OnboardingView()
        }
        .task {
            showOnboardingIfNeeded()
            timerCenter.cleanUpLeftoverActivities()
        }
        .widgetSync()
        .onOpenURL { url in
            if let link = WidgetLink(url) {
                open(link)
            } else if let address = ImportLink.recipeAddress(in: url) {
                navigation.request(.importRecipe(address: address))
            } else if url.isFileURL, url.pathExtension.lowercased() == "favoriterecipe" {
                navigation.request(.openRecipeFile(url))
            }
        }
    }

    /// Opens what a widget was tapped for.
    private func open(_ link: WidgetLink) {
        switch link {
        case .recipe(let id):
            navigation.showRecipe(id: id)
        case .shoppingList:
            navigation.selectedTab = .shopping
        }
    }

    /// New users see the introduction once. People who already have recipes
    /// (an update, or recipes synced from iCloud) are not interrupted.
    private func showOnboardingIfNeeded() {
        guard !hasSeenOnboarding else { return }
        let recipeCount = (try? modelContext.fetchCount(FetchDescriptor<Recipe>())) ?? 0
        if recipeCount == 0 {
            navigation.isShowingOnboarding = true
        } else {
            hasSeenOnboarding = true
        }
    }
}
