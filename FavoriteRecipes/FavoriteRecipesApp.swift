import SwiftUI
import SwiftData
import AppIntents

@main
struct FavoriteRecipesApp: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    let sharedModelContainer: ModelContainer
    @State private var navigation: AppNavigation
    @State private var undoDelete: UndoDeleteModel
    @State private var shoppingStore: ShoppingStore
    @State private var timerCenter: TimerCenter
    @State private var cloudSync: CloudSyncMonitor

    init() {
        #if DEBUG
        // Developer tool: creates the full CloudKit schema in Development, then quits.
        if CloudKitSchemaInitializer.isRequested {
            CloudKitSchemaInitializer.runAndExit(for: [Recipe.self])
        }
        #endif

        let schema = Schema([Recipe.self])
        if UITestSupport.isActive { UITestSupport.prepareDefaults() }
        let prepared = UITestSupport.isActive
            ? UITestSupport.makeContainer(schema: schema).map { (container: $0, isCloudBacked: false) }
            : ModelContainer.make(schema: schema)
        if let prepared {
            sharedModelContainer = prepared.container
        } else {
            // An in-memory store is the last resort; there is nothing left to fall back to.
            // swiftlint:disable:next force_try
            sharedModelContainer = try! ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(isStoredInMemoryOnly: true)]
            )
        }

        let shoppingStore = UITestSupport.isActive ? UITestSupport.makeShoppingStore() : ShoppingStore.synced()
        _shoppingStore = State(initialValue: shoppingStore)
        _undoDelete = State(initialValue: UndoDeleteModel(shopping: shoppingStore))
        let timerCenter = UITestSupport.isActive
            ? TimerCenter(notifier: SilentTimerNotifier(), activities: NoTimerActivities())
            : TimerCenter()
        _timerCenter = State(initialValue: timerCenter)
        let cloudSync = UITestSupport.isActive
            ? UITestSupport.makeCloudSyncMonitor()
            : CloudSyncMonitor(isCloudBacked: prepared?.isCloudBacked ?? false,
                               containerID: ModelContainer.cloudKitContainerID)
        cloudSync.start()
        _cloudSync = State(initialValue: cloudSync)

        // App Intents (Siri, Shortcuts, Spotlight) use the same store and navigation as the UI.
        let container = sharedModelContainer
        let navigation = AppNavigation()
        _navigation = State(initialValue: navigation)
        if UITestSupport.isActive && ShowcaseData.isActive {
            ShowcaseData.prepare(container: container, shopping: shoppingStore,
                                 timers: timerCenter, navigation: navigation)
        }
        AppDependencyManager.shared.add(dependency: container)
        AppDependencyManager.shared.add(dependency: navigation)
        AppDependencyManager.shared.add(dependency: shoppingStore)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(navigation)
                .environment(undoDelete)
                .environment(shoppingStore)
                .environment(timerCenter)
                .environment(cloudSync)
        }
        .modelContainer(sharedModelContainer)
        .commands {
            #if targetEnvironment(macCatalyst)
            MacAppCommands()
            #endif
            // Keyboard shortcuts for iPad and Mac.
            CommandGroup(replacing: .newItem) {
                Button(.newRecipeMenu, systemImage: "square.and.pencil") {
                    navigation.request(.newRecipe)
                }
                .keyboardShortcut("n")
                Button(.importFromWeb, systemImage: "globe") {
                    navigation.request(.importRecipe(address: nil))
                }
                .keyboardShortcut("i")
            }
            CommandGroup(after: .importExport) {
                Button(.createBackupMenu, systemImage: "archivebox") {
                    navigation.request(.createBackup)
                }
                Button(.restoreBackupMenu, systemImage: "clock.arrow.circlepath") {
                    navigation.request(.restoreBackup)
                }
            }
        }

        #if targetEnvironment(macCatalyst)
        // Settings and About are separate windows on the Mac. They never handle opened
        // links or files; those always go to the main window.
        WindowGroup(for: MacWindow.self) { $window in
            if let window {
                MacWindowContent(window: window)
                    .environment(navigation)
                    .environment(undoDelete)
                    .environment(shoppingStore)
                    .environment(timerCenter)
                    .environment(cloudSync)
            }
        }
        .modelContainer(sharedModelContainer)
        .handlesExternalEvents(matching: [])
        #endif
    }
}
