import FoundationModels

/// Categories the language model may choose from; mirrors `RecipeCategory`.
@Generable
enum SuggestedCategory: CaseIterable {
    case meat, noodles, fish, vegetarian, vegan, salad, soup, bread, breakfast, cake, cookies, dessert, drinks

    var recipeCategory: RecipeCategory {
        switch self {
        case .meat:       .meat
        case .noodles:    .noodles
        case .fish:       .fish
        case .vegetarian: .vegetarian
        case .vegan:      .vegan
        case .salad:      .salad
        case .soup:       .soup
        case .bread:      .bread
        case .breakfast:  .breakfast
        case .cake:       .cake
        case .cookies:    .cookies
        case .dessert:    .dessert
        case .drinks:     .drinks
        }
    }
}
