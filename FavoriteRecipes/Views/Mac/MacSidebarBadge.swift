/// The number next to "Recipes" in the Mac sidebar, like the counts in Mail or Notes.
/// The Mac title bar doesn't show the count subtitle that iPhone and iPad have.
enum MacSidebarBadge {
    /// The badge value for `count` recipes; zero hides the badge, as on iPhone and iPad.
    static func count(_ count: Int) -> Int {
        #if targetEnvironment(macCatalyst)
        count
        #else
        0
        #endif
    }
}
