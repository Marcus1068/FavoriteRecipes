import CoreGraphics

/// How large the animation under a cooking step may be, so it fits on the page.
nonisolated enum CookingAnimationLayout {
    /// The largest scene size, also on big screens.
    static let maximumSize: CGFloat = 250
    /// Below this the scene is too small to read, so it is left out.
    static let minimumSize: CGFloat = 70
    /// The scene's height compared with its size; the oven's temperature adds a line below it.
    static let heightPerSize: CGFloat = 1.3

    /// The scene size for the preferred size and the height left under the step's text,
    /// or nil when not even the smallest scene fits.
    static func sceneSize(preferred: CGFloat, availableHeight: CGFloat) -> CGFloat? {
        let fitting = min(preferred, maximumSize, availableHeight / heightPerSize)
        return fitting >= minimumSize ? fitting : nil
    }
}
