import SwiftUI

extension EnvironmentValues {
    /// Set by `RecipesPageLayout` when the screen is too short for the regular sizes:
    /// the carousel card and the favorite tiles then use their compact sizes.
    @Entry var isRecipesPageCompact = false
}
