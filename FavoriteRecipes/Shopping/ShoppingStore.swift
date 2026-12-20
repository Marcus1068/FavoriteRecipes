import Foundation
import Observation

/// The shopping list: recipes the user added, which items are ticked, and the merged list built from them.
///
/// It is saved on the device and, when a cloud store is given, mirrored to iCloud key-value storage so
/// the user's other devices see the same list. The newer of the two copies wins.
@MainActor
@Observable
final class ShoppingStore {
    private(set) var recipes: [ShoppingRecipe] = []
    private(set) var checkedIDs: Set<String> = []
    /// Set when something was added, so the app can confirm it briefly.
    private(set) var lastAddedTitle: String?
    private(set) var addedCount = 0

    private let defaults: UserDefaults
    private let key: String
    private let cloud: ShoppingCloudStoring?
    /// When the list last changed on any device; decides which copy wins.
    private var modified: Date = .distantPast
    /// When a newer list from another device was last taken over, for the iCloud status.
    private(set) var lastReceivedFromCloud: Date?

    /// Whether the list is mirrored to iCloud.
    var syncsWithCloud: Bool { cloud != nil }

    /// - Parameter cloud: Where to mirror the list; `nil` keeps it on this device only.
    init(defaults: UserDefaults = .standard, key: String = "shoppingList", cloud: ShoppingCloudStoring? = nil) {
        self.defaults = defaults
        self.key = key
        self.cloud = cloud
        load()
        if let cloud {
            cloud.synchronize()
            cloudDidChange()
            if let store = cloud as? NSUbiquitousKeyValueStore {
                // The store lives as long as the app, so the observer is never removed.
                NotificationCenter.default.addObserver(
                    forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
                    object: store,
                    queue: .main
                ) { [weak self] _ in
                    MainActor.assumeIsolated { self?.cloudDidChange() }
                }
            }
        }
    }

    /// The list as kept in iCloud, on this device's normal store.
    static func synced() -> ShoppingStore {
        ShoppingStore(cloud: NSUbiquitousKeyValueStore.default)
    }

    // MARK: - Reading

    /// The merged list, in the order the ingredients were added.
    var items: [ShoppingItem] { ShoppingListBuilder.items(from: recipes) }

    var isEmpty: Bool { recipes.isEmpty }

    func isChecked(_ item: ShoppingItem) -> Bool { checkedIDs.contains(item.id) }

    /// The items still to buy, one per line, for sharing as text.
    var shareText: String {
        items.filter { !isChecked($0) }.map { "• " + $0.text }.joined(separator: "\n")
    }

    /// The items still to buy, for Reminders.
    var openItemTexts: [String] {
        items.filter { !isChecked($0) }.map(\.text)
    }

    // MARK: - Changing

    /// Adds a recipe. A recipe that is already on the list is replaced, for example with other servings.
    func add(_ recipe: ShoppingRecipe) {
        guard !recipe.ingredients.isEmpty else { return }
        if let index = recipes.firstIndex(where: { $0.id == recipe.id }) {
            recipes[index] = recipe
        } else {
            recipes.append(recipe)
        }
        lastAddedTitle = recipe.title
        addedCount += 1
        save()
    }

    /// Adds an item typed in by hand, such as "Milk" or "2 l milk". It is read like an ingredient,
    /// so its amount is added up with the same ingredient from recipes.
    func addManualItem(_ text: String) {
        let line = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !line.isEmpty else { return }
        let ingredient = IngredientParser.parse(line)
        if let index = recipes.firstIndex(where: \.isManual) {
            recipes[index].ingredients.append(ingredient)
        } else {
            var manual = ShoppingRecipe.manual()
            manual.ingredients = [ingredient]
            recipes.append(manual)
        }
        // Typing an item in shows it at once, so there is no "added" notice.
        save()
    }

    /// Whether the item comes only from items typed in by hand, so it can be removed on its own.
    func isManualOnly(_ item: ShoppingItem) -> Bool {
        var fromManual = false
        for recipe in recipes {
            let contains = recipe.ingredients.contains { ShoppingListBuilder.groupKey(for: $0) == item.id }
            guard contains else { continue }
            if !recipe.isManual { return false }
            fromManual = true
        }
        return fromManual
    }

    /// Removes an item typed in by hand; ingredients from recipes stay.
    func removeManualItem(_ item: ShoppingItem) {
        guard let index = recipes.firstIndex(where: \.isManual) else { return }
        recipes[index].ingredients.removeAll { ShoppingListBuilder.groupKey(for: $0) == item.id }
        if recipes[index].ingredients.isEmpty {
            recipes.remove(at: index)
        }
        pruneChecked()
        save()
    }

    func remove(_ recipe: ShoppingRecipe) {
        recipes.removeAll { $0.id == recipe.id }
        pruneChecked()
        save()
    }

    /// Ticks and unticks items by id, such as the ticks from the shopping list widget.
    /// Ids of items that are no longer on the list are left out.
    func applyTicks(_ ticks: [String: Bool]) {
        let current = Set(items.map(\.id))
        var checked = checkedIDs
        for (id, isChecked) in ticks where current.contains(id) {
            if isChecked { checked.insert(id) } else { checked.remove(id) }
        }
        guard checked != checkedIDs else { return }
        checkedIDs = checked
        save()
    }

    func toggle(_ item: ShoppingItem) {
        if !checkedIDs.insert(item.id).inserted {
            checkedIDs.remove(item.id)
        }
        save()
    }

    /// Removes the ticked items from the list.
    func clearChecked() {
        let checked = checkedIDs
        for index in recipes.indices {
            recipes[index].ingredients.removeAll { checked.contains(ShoppingListBuilder.groupKey(for: $0)) }
        }
        recipes.removeAll { $0.ingredients.isEmpty }
        checkedIDs = []
        save()
    }

    func clearAll() {
        recipes = []
        checkedIDs = []
        save()
    }

    func dismissAddedNotice() {
        lastAddedTitle = nil
    }

    // MARK: - Following the recipes

    /// Takes deleted recipes off the list and returns what was removed, so undoing the deletion
    /// can put it back.
    @discardableResult
    func removeRecipes(withIDs ids: Set<UUID>) -> [ShoppingRecipe] {
        let removed = recipes.filter { ids.contains($0.id) }
        guard !removed.isEmpty else { return [] }
        recipes.removeAll { ids.contains($0.id) }
        pruneChecked()
        save()
        return removed
    }

    /// Puts recipes back that `removeRecipes(withIDs:)` took off, without the "added" notice.
    func restore(_ removed: [ShoppingRecipe]) {
        let current = Set(recipes.map(\.id))
        let missing = removed.filter { !current.contains($0.id) }
        guard !missing.isEmpty else { return }
        recipes.append(contentsOf: missing)
        save()
    }

    /// Brings a recipe on the list up to date after it was edited.
    /// - Parameter previousServings: The servings the recipe was written for before the edit.
    func update(from recipe: Recipe, previousServings: Int?, ingredientsChanged: Bool) {
        guard let index = recipes.firstIndex(where: { $0.id == recipe.id }) else { return }
        let updated = recipes[index].updated(
            title: recipe.displayName,
            ingredients: ingredientsChanged ? IngredientParser.parseLines(recipe.ingredientsText) : nil,
            servings: recipe.servings,
            previousServings: previousServings
        )
        guard updated != recipes[index] else { return }
        if updated.ingredients.isEmpty {
            recipes.remove(at: index)
        } else {
            recipes[index] = updated
        }
        pruneChecked()
        save()
    }

    /// Forget ticks for items that are no longer on the list.
    private func pruneChecked() {
        let current = Set(items.map(\.id))
        checkedIDs = checkedIDs.intersection(current)
    }

    // MARK: - Backup

    /// The list for a backup, in the format the app saves it; `nil` when the list is empty.
    func backupData() -> Data? {
        guard !recipes.isEmpty else { return nil }
        return try? JSONEncoder().encode(SavedState(recipes: recipes, checkedIDs: checkedIDs, modified: modified))
    }

    /// Adds the recipes of a list from a backup that are not on the list yet, and returns how many.
    /// Ticks from the backup only apply to items that were not on the list before.
    @discardableResult
    func merge(backupData: Data) -> Int {
        guard let state = Self.decode(backupData) else { return 0 }
        let current = Set(recipes.map(\.id))
        let added = state.recipes.filter { !current.contains($0.id) && !$0.ingredients.isEmpty }
        guard !added.isEmpty else { return 0 }
        let itemsBefore = Set(items.map(\.id))
        recipes.append(contentsOf: added)
        checkedIDs.formUnion(state.checkedIDs.subtracting(itemsBefore))
        pruneChecked()
        save()
        return added.count
    }

    // MARK: - Saving

    private struct SavedState: Codable {
        var recipes: [ShoppingRecipe]
        var checkedIDs: Set<String>
        /// Missing in lists saved before syncing existed; those count as oldest.
        var modified: Date?
    }

    private func save() {
        modified = .now
        let state = SavedState(recipes: recipes, checkedIDs: checkedIDs, modified: modified)
        let data = try? JSONEncoder().encode(state)
        defaults.set(data, forKey: key)
        cloud?.set(data, forKey: key)
    }

    private func load() {
        guard let state = Self.decode(defaults.data(forKey: key)) else { return }
        apply(state)
    }

    /// Brings this device and iCloud to the newer of the two lists.
    /// Called at launch and whenever another device changed the list.
    func cloudDidChange() {
        guard let cloud else { return }
        let cloudData = cloud.data(forKey: key)
        if let cloudState = Self.decode(cloudData) {
            let cloudModified = cloudState.modified ?? .distantPast
            if cloudModified > modified {
                apply(cloudState)
                defaults.set(cloudData, forKey: key)
                lastReceivedFromCloud = .now
            } else if modified > cloudModified {
                // Changed here while the other copy could not be reached.
                cloud.set(defaults.data(forKey: key), forKey: key)
            }
        } else if !recipes.isEmpty {
            // The first device with a list fills iCloud. Saving stamps a list from before syncing
            // with a date, so other devices take it over.
            save()
        }
    }

    private func apply(_ state: SavedState) {
        recipes = state.recipes
        checkedIDs = state.checkedIDs
        modified = state.modified ?? .distantPast
    }

    private static func decode(_ data: Data?) -> SavedState? {
        data.flatMap { try? JSONDecoder().decode(SavedState.self, from: $0) }
    }
}
