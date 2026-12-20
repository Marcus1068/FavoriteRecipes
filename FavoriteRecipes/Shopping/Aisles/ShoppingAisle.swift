import Foundation

/// A part of the supermarket, in the order most shops are walked through.
/// The shopping list groups its items by aisle, so related things are next to each other.
nonisolated enum ShoppingAisle: Int, CaseIterable, Identifiable, Sendable {
    case produce
    case bakery
    case dairy
    case meatAndFish
    case pantry
    case baking
    case spices
    case frozen
    case drinks
    case other

    var id: Int { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .produce:     .aisleProduce
        case .bakery:      .aisleBakery
        case .dairy:       .aisleDairy
        case .meatAndFish: .aisleMeatAndFish
        case .pantry:      .aislePantry
        case .baking:      .aisleBaking
        case .spices:      .aisleSpices
        case .frozen:      .aisleFrozen
        case .drinks:      .aisleDrinks
        case .other:       .aisleOther
        }
    }

    var systemImage: String {
        switch self {
        case .produce:     "carrot"
        case .bakery:      "storefront"
        case .dairy:       "refrigerator"
        case .meatAndFish: "fish"
        case .pantry:      "cabinet"
        case .baking:      "scalemass"
        case .spices:      "leaf"
        case .frozen:      "snowflake"
        case .drinks:      "waterbottle"
        case .other:       "basket"
        }
    }
}
