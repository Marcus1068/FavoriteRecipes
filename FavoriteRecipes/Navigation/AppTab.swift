/// The app's top-level tabs.
enum AppTab: Hashable {
    case recipes, shopping, options, about

    /// Whether the tab appears in the tab bar or sidebar. On the Mac, Options is the
    /// Settings window (⌘,) and About is in the app menu, as Mac apps expect.
    var isShownAsTab: Bool {
        #if targetEnvironment(macCatalyst)
        self == .recipes || self == .shopping
        #else
        true
        #endif
    }
}
