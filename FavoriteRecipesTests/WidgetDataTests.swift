import Foundation
import Testing
@testable import FavoriteRecipes

struct WidgetDataTests {

    private func makeDefaults() -> UserDefaults {
        let name = "WidgetDataTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name) ?? .standard
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    private func recipe(_ title: String, image: Bool) -> WidgetRecipe {
        WidgetRecipe(id: UUID(), title: title, emoji: "🍝", imageSize: image ? 1000 : nil)
    }

    // MARK: - Recipe of the day

    @Test func recipeOfTheDayChangesDailyAndPrefersPhotos() throws {
        let recipes = [recipe("A", image: true), recipe("B", image: false), recipe("C", image: true)]
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Europe/Berlin"))
        let today = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 9)))
        let tomorrow = try #require(calendar.date(byAdding: .day, value: 1, to: today))
        let laterToday = try #require(calendar.date(byAdding: .hour, value: 10, to: today))

        let first = try #require(RecipeOfTheDay.recipe(in: recipes, on: today, calendar: calendar))
        let second = try #require(RecipeOfTheDay.recipe(in: recipes, on: tomorrow, calendar: calendar))
        #expect(first.hasImage && second.hasImage)
        #expect(first != second)
        #expect(RecipeOfTheDay.recipe(in: recipes, on: laterToday, calendar: calendar) == first)
        // The order doesn't depend on how the app listed the recipes.
        #expect(RecipeOfTheDay.recipe(in: recipes.reversed(), on: today, calendar: calendar) == first)
    }

    @Test func recipeOfTheDayWithoutPhotosOrRecipes() {
        let plain = recipe("B", image: false)
        #expect(RecipeOfTheDay.recipe(in: [plain], on: .now) == plain)
        #expect(RecipeOfTheDay.recipe(in: [], on: .now) == nil)
    }

    @Test func nextChangeIsMidnight() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Europe/Berlin"))
        let evening = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 22)))
        let midnight = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 21)))
        #expect(RecipeOfTheDay.nextChange(after: evening, calendar: calendar) == midnight)
    }

    // MARK: - Links

    @Test func linksRoundTrip() {
        let id = UUID()
        #expect(WidgetLink(WidgetLink.recipe(id).url) == .recipe(id))
        #expect(WidgetLink(WidgetLink.shoppingList.url) == .shoppingList)
    }

    @Test func otherLinksAreNotWidgetLinks() throws {
        #expect(WidgetLink(try #require(URL(string: "favoriterecipes://import?url=https://example.com"))) == nil)
        #expect(WidgetLink(try #require(URL(string: "favoriterecipes://recipe/not-an-id"))) == nil)
        #expect(WidgetLink(try #require(URL(string: "https://example.com/recipe/x"))) == nil)
    }

    // MARK: - Ticks from the widget

    @Test func ticksAreKeptUntilTaken() {
        let ticks = WidgetShoppingTicks(defaults: makeDefaults())
        ticks.record(true, itemID: "mehl|mass")
        ticks.record(false, itemID: "salz|none")
        ticks.record(false, itemID: "mehl|mass")
        #expect(ticks.take() == ["mehl|mass": false, "salz|none": false])
        #expect(ticks.take().isEmpty)
    }

    @Test func snapshotTicksAnItem() {
        var snapshot = WidgetSnapshot(shopping: [WidgetShoppingItem(id: "a", text: "Mehl", isChecked: false)])
        snapshot.setChecked(true, itemID: "a")
        snapshot.setChecked(true, itemID: "missing")
        #expect(snapshot.shopping == [WidgetShoppingItem(id: "a", text: "Mehl", isChecked: true)])
    }

    @Test func snapshotSavesAndLoads() throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "WidgetSnapshot-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let snapshot = WidgetSnapshot(recipes: [recipe("A", image: true)],
                                      shopping: [WidgetShoppingItem(id: "a", text: "Mehl", isChecked: true)])
        snapshot.save(to: url)
        #expect(WidgetSnapshot.load(from: url) == snapshot)
        #expect(WidgetSnapshot.load(from: url.appending(path: "missing")) == WidgetSnapshot())
    }

    @Test func storeTakesOverTicksForItemsOnTheList() {
        let store = ShoppingStore(defaults: makeDefaults())
        store.addManualItem("Milch")
        store.addManualItem("Butter")
        let milk = store.items[0], butter = store.items[1]
        store.toggle(butter)

        store.applyTicks([milk.id: true, butter.id: false, "gone|none": true])

        #expect(store.isChecked(milk))
        #expect(!store.isChecked(butter))
        #expect(store.checkedIDs == [milk.id])
    }

    @Test func widgetItemsFollowTheAisleOrder() {
        let store = ShoppingStore(defaults: makeDefaults())
        store.addManualItem("Salz")
        store.addManualItem("Tomaten")
        let grouped = WidgetSnapshotWriter.shoppingItems(of: store, groupedByAisle: true)
        let added = WidgetSnapshotWriter.shoppingItems(of: store, groupedByAisle: false)
        #expect(grouped.map(\.text) == ["Tomaten", "Salz"])
        #expect(added.map(\.text) == ["Salz", "Tomaten"])
    }
}
