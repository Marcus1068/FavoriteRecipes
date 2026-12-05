import Foundation
import SwiftData

extension Recipe {
    /// An unsaved copy to start a variation from. It gets a new id and creation date,
    /// is not a favorite and has no rating or cooking history.
    func makeCopy(named copyName: String) -> Recipe {
        let copy = RecipeSnapshot(self).makeRecipe()
        copy.id = UUID()
        copy.name = copyName
        copy.createdAt = .now
        copy.isFavorite = false
        copy.rating = 0
        copy.cookHistoryData = nil
        return copy
    }

    /// An unsaved copy named "<name> (copy)", to open as a draft: it is only saved when the user adds it.
    var duplicateDraft: Recipe {
        makeCopy(named: String(localized: .copyOfName(displayName)))
    }
}
