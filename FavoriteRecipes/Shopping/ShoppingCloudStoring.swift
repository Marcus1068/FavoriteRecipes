import Foundation

/// Where the shopping list is mirrored so it reaches the user's other devices.
///
/// The app uses iCloud key-value storage (`NSUbiquitousKeyValueStore`); tests pass a fake.
protocol ShoppingCloudStoring: AnyObject {
    func data(forKey key: String) -> Data?
    func set(_ data: Data?, forKey key: String)
    @discardableResult func synchronize() -> Bool
}

extension NSUbiquitousKeyValueStore: ShoppingCloudStoring {}
