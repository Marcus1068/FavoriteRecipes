import Foundation

/// How the recipes screen shows its recipes: the photo carousel or, on the Mac, a grid.
enum RecipeLayout: String, CaseIterable, Identifiable {
    case carousel, grid

    var id: Self { self }

    /// The `UserDefaults` key of the chosen layout.
    static let storageKey = "recipeLayout"

    /// The grid is offered on the Mac, where large windows and a pointer suit it better than
    /// the touch-made carousel. iPhone and iPad always show the carousel.
    static var isGridAvailable: Bool {
        #if targetEnvironment(macCatalyst)
        true
        #else
        false
        #endif
    }

    /// The layout to show for a stored choice; the grid only where it is available.
    static func effective(_ stored: RecipeLayout) -> RecipeLayout {
        isGridAvailable ? stored : .carousel
    }

    var localizedName: LocalizedStringResource {
        switch self {
        case .carousel: .layoutCarousel
        case .grid:     .layoutGrid
        }
    }

    var systemImage: String {
        switch self {
        case .carousel: "rectangle.stack"
        case .grid:     "square.grid.2x2"
        }
    }
}
