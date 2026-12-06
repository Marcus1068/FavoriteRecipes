import Foundation
import SwiftUI

enum RecipeCategory: String, Codable, CaseIterable, Identifiable {
    case meat        = "Meat"
    case noodles     = "Noodles"
    case fish        = "Fish"
    case vegetarian  = "Vegetarian"
    case vegan       = "Vegan"
    case salad       = "Salad"
    case soup        = "Soup"
    case bread       = "Bread"
    case breakfast   = "Breakfast"
    case cake        = "Cake"
    case cookies     = "Cookies"
    case dessert     = "Dessert"
    case drinks      = "Drinks"

    var id: Self { self }

    /// Localized display name. `rawValue` is persisted and must not change.
    var localizedName: LocalizedStringResource {
        switch self {
        case .meat:        .categoryMeat
        case .noodles:     .categoryNoodles
        case .fish:        .categoryFish
        case .vegetarian:  .categoryVegetarian
        case .vegan:       .categoryVegan
        case .salad:       .categorySalad
        case .soup:        .categorySoup
        case .bread:       .categoryBread
        case .breakfast:   .categoryBreakfast
        case .cake:        .categoryCake
        case .cookies:     .categoryCookies
        case .dessert:     .categoryDessert
        case .drinks:      .categoryDrinks
        }
    }

    var icon: String {
        switch self {
        case .meat:        "🥩"
        case .noodles:     "🍝"
        case .fish:        "🐟"
        case .vegetarian:  "🥦"
        case .vegan:       "🌱"
        case .salad:       "🥗"
        case .soup:        "🍲"
        case .bread:       "🍞"
        case .breakfast:   "🥞"
        case .cake:        "🎂"
        case .cookies:     "🍪"
        case .dessert:     "🍨"
        case .drinks:      "🥤"
        }
    }

    var color: Color {
        switch self {
        case .meat:        .red
        case .noodles:     .orange
        case .fish:        .blue
        case .vegetarian:  .green
        case .vegan:       .mint
        case .salad:       Color(red: 0.55, green: 0.72, blue: 0.15)
        case .soup:        Color(red: 0.85, green: 0.55, blue: 0.15)
        case .bread:       Color(red: 0.78, green: 0.60, blue: 0.35)
        case .breakfast:   .yellow
        case .cake:        .pink
        case .cookies:     Color(red: 0.72, green: 0.45, blue: 0.20)
        case .dessert:     .purple
        case .drinks:      .teal
        }
    }
}
