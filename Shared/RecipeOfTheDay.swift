import Foundation

/// Picks the recipe the widget shows on a day. Every day brings the next one, and recipes with a
/// photo come first, because the widget looks best with one.
/// This file is part of both the app and the widget extension.
nonisolated enum RecipeOfTheDay {
    static func recipe(in recipes: [WidgetRecipe], on date: Date, calendar: Calendar = .current) -> WidgetRecipe? {
        let withImages = recipes.filter(\.hasImage)
        let pool = (withImages.isEmpty ? recipes : withImages).sorted { $0.id.uuidString < $1.id.uuidString }
        guard !pool.isEmpty else { return nil }
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        return pool[day % pool.count]
    }

    /// The start of the next day, when the widget shows the next recipe.
    static func nextChange(after date: Date, calendar: Calendar = .current) -> Date {
        calendar.nextDate(after: date, matching: DateComponents(hour: 0, minute: 0), matchingPolicy: .nextTime)
            ?? date.addingTimeInterval(24 * 60 * 60)
    }
}
