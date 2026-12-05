import Foundation
import Testing
@testable import FavoriteRecipes

/// Stands in for iCloud key-value storage; two stores sharing one fake act like two devices.
private final class FakeCloud: ShoppingCloudStoring {
    var values: [String: Data] = [:]
    func data(forKey key: String) -> Data? { values[key] }
    func set(_ data: Data?, forKey key: String) { values[key] = data }
    func synchronize() -> Bool { true }
}

@MainActor
struct ShoppingSyncTests {
    private func recipe(_ title: String, _ lines: String) -> ShoppingRecipe {
        ShoppingRecipe(id: UUID(), title: title, servings: nil, ingredients: IngredientParser.parseLines(lines))
    }

    /// A device: its own defaults, optionally connected to the shared cloud.
    private func device(_ cloud: FakeCloud?, defaults: UserDefaults? = nil) -> (ShoppingStore, UserDefaults) {
        let defaults = defaults ?? {
            let suite = UUID().uuidString
            let defaults = UserDefaults(suiteName: suite)!
            defaults.removePersistentDomain(forName: suite)
            return defaults
        }()
        return (ShoppingStore(defaults: defaults, cloud: cloud), defaults)
    }

    @Test func aListAddedOnOneDeviceAppearsOnAnother() {
        let cloud = FakeCloud()
        let (phone, _) = device(cloud)
        phone.add(recipe("Pasta", "400 g spaghetti\n4 eggs"))

        let (mac, _) = device(cloud)
        #expect(mac.recipes.map(\.title) == ["Pasta"])
        #expect(mac.items.count == 2)
    }

    @Test func changesFromAnotherDeviceAreTakenOver() {
        let cloud = FakeCloud()
        let (phone, _) = device(cloud)
        let (mac, macDefaults) = device(cloud)

        phone.add(recipe("Pasta", "4 eggs"))
        phone.toggle(phone.items[0])
        mac.cloudDidChange()

        #expect(mac.recipes.map(\.title) == ["Pasta"])
        #expect(mac.isChecked(mac.items[0]), "Ticks are synced too")
        // Kept on the Mac as well, for the next launch without a connection.
        #expect(ShoppingStore(defaults: macDefaults).recipes.count == 1)
    }

    @Test func clearingTheListReachesTheOtherDevice() {
        let cloud = FakeCloud()
        let (phone, _) = device(cloud)
        phone.add(recipe("Pasta", "4 eggs"))
        let (mac, _) = device(cloud)
        #expect(!mac.isEmpty)

        phone.clearAll()
        mac.cloudDidChange()
        #expect(mac.isEmpty)
    }

    @Test func aNewerListOnTheDeviceIsNotReplacedButUploaded() {
        let cloud = FakeCloud()
        let (phone, _) = device(cloud)
        phone.add(recipe("Old", "1 leek"))

        // Changed on the Mac while it was offline, so later than the iCloud copy.
        let (offlineMac, macDefaults) = device(nil)
        offlineMac.add(recipe("New", "2 eggs"))

        let (mac, _) = device(cloud, defaults: macDefaults)
        #expect(mac.recipes.map(\.title) == ["New"])
        let (otherDevice, _) = device(cloud)
        #expect(otherDevice.recipes.map(\.title) == ["New"])
    }

    @Test func aListFromBeforeSyncingFillsAnEmptyCloud() throws {
        // Saved by an earlier version: no modification date.
        struct OldState: Codable {
            var recipes: [ShoppingRecipe]
            var checkedIDs: Set<String>
        }
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        let old = OldState(recipes: [recipe("Soup", "1 leek")], checkedIDs: [])
        defaults.set(try JSONEncoder().encode(old), forKey: "shoppingList")
        let decoded = ShoppingStore(defaults: defaults)
        try #require(decoded.recipes.count == 1)

        let cloud = FakeCloud()
        _ = device(cloud, defaults: defaults)
        let (otherDevice, _) = device(cloud)
        #expect(otherDevice.recipes.map(\.title) == ["Soup"])
    }

    @Test func withoutACloudNothingIsShared() {
        let (phone, _) = device(nil)
        phone.add(recipe("Pasta", "4 eggs"))
        let (mac, _) = device(nil)
        #expect(mac.isEmpty)
    }
}
