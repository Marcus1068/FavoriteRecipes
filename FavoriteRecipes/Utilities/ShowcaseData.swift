import Foundation
import SwiftData

/// Recipes with photos, ratings and full texts for App Store screenshots.
///
/// Loaded only together with `-ui-testing` and the launch argument `-ui-showcase`,
/// so it never touches a real library. The texts follow the app's language (English,
/// German, Spanish, Italian or French). The recipes are in `ShowcaseData+Recipes.swift`.
enum ShowcaseData {
    static var isActive: Bool { CommandLine.arguments.contains("-ui-showcase") }

    /// A screen to open right after launch, for platforms where UI tests cannot tap
    /// through the app (Mac): `-ui-showcase-screen reading|cooking|shopping`, and on the Mac
    /// also `settings|about` for the Settings and About windows.
    enum Screen: String {
        case reading, cooking, editor, shopping, settings, about
    }

    static var screen: Screen? {
        guard isActive, let index = CommandLine.arguments.firstIndex(of: "-ui-showcase-screen"),
              CommandLine.arguments.indices.contains(index + 1)
        else { return nil }
        return Screen(rawValue: CommandLine.arguments[index + 1])
    }

    /// Whether the recipes screen should open the featured recipe on launch.
    static var opensRecipe: Bool { screen == .reading || screen == .cooking || screen == .editor }

    /// Fills the shopping list with the first two recipes, starts a timer for the cooking
    /// screen and picks the tab to show.
    static func prepare(container: ModelContainer, shopping: ShoppingStore,
                        timers: TimerCenter, navigation: AppNavigation) {
        let newestFirst = FetchDescriptor<Recipe>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        let recipes = ((try? container.mainContext.fetch(newestFirst)) ?? []).filter { !$0.isFavorite }
        for recipe in recipes.prefix(2) {
            shopping.add(recipe.shoppingRecipe)
        }
        switch screen {
        case .shopping:
            navigation.selectedTab = .shopping
        case .cooking:
            if let featured = recipes.first {
                let length = Duration.seconds(480)
                    .formatted(.units(allowed: [.hours, .minutes, .seconds], width: .abbreviated))
                _ = timers.start(seconds: 480, title: "\(featured.displayName) · \(length)")
            }
        default:
            break
        }
    }
}
