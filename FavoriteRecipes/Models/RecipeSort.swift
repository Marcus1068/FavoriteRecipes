import Foundation

/// How recipes are ordered in the carousel and list.
enum RecipeSort: String, CaseIterable, Identifiable {
    case newest, oldest, name, rating, recentlyCooked

    var id: Self { self }

    var localizedName: LocalizedStringResource {
        switch self {
        case .newest:         .sortNewest
        case .oldest:         .sortOldest
        case .name:           .sortName
        case .rating:         .sortRating
        case .recentlyCooked: .sortRecentlyCooked
        }
    }

    var icon: String {
        switch self {
        case .newest, .oldest: "calendar"
        case .name:            "textformat"
        case .rating:          "star"
        case .recentlyCooked:  "frying.pan"
        }
    }

    /// Returns the recipes in this order. Ties fall back to newest first so the order is stable.
    func sorted(_ recipes: [Recipe]) -> [Recipe] {
        recipes.sorted { lhs, rhs in
            switch self {
            case .newest:
                return lhs.createdAt > rhs.createdAt
            case .oldest:
                return lhs.createdAt < rhs.createdAt
            case .name:
                let order = lhs.displayName.localizedStandardCompare(rhs.displayName)
                return order == .orderedSame ? lhs.createdAt > rhs.createdAt : order == .orderedAscending
            case .rating:
                return lhs.rating == rhs.rating ? lhs.createdAt > rhs.createdAt : lhs.rating > rhs.rating
            case .recentlyCooked:
                switch (lhs.lastCookedAt, rhs.lastCookedAt) {
                case let (x?, y?): return x == y ? lhs.createdAt > rhs.createdAt : x > y
                case (_?, nil):    return true
                case (nil, _?):    return false
                case (nil, nil):   return lhs.createdAt > rhs.createdAt
                }
            }
        }
    }
}
