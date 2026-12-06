import SwiftUI

/// The recipe count under the "My Recipes" title: "5 recipes", or "3 of 5 recipes"
/// while a search or filter hides some of them.
enum RecipeCountSummary: Equatable {
    /// No recipes yet; the empty state already says so.
    case none
    case all(Int)
    case filtered(shown: Int, total: Int)

    init(shown: Int, total: Int) {
        if total == 0 {
            self = .none
        } else if shown < total {
            self = .filtered(shown: shown, total: total)
        } else {
            self = .all(total)
        }
    }

    var text: Text {
        switch self {
        case .none:                           Text(verbatim: "")
        case .all(let total):                 Text(.recipeCount(total))
        case .filtered(let shown, let total): Text(.recipeCountFiltered(shown, total: total))
        }
    }
}
