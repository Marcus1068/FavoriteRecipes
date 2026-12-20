import UIKit
import WidgetKit

/// Writes what the widgets show into the app group and asks them to reload.
///
/// Recipes are written with a small copy of their photo; a photo is only made again when its size
/// changed, so a new photo shows up and unchanged ones cost nothing.
enum WidgetSnapshotWriter {
    /// The longest side of a widget photo in pixels, enough for the large widget.
    private static let imagePixels: CGFloat = 700

    static func writeRecipes(_ recipes: [Recipe]) async {
        guard let imagesURL = WidgetStorage.imagesURL else { return }
        var snapshot = WidgetSnapshot.load()
        let previousSizes = Dictionary(snapshot.recipes.map { ($0.id, $0.imageSize) }) { first, _ in first }
        try? FileManager.default.createDirectory(at: imagesURL, withIntermediateDirectories: true)

        var widgetRecipes: [WidgetRecipe] = []
        for recipe in recipes {
            let imageData = recipe.recipeImageData
            let widgetRecipe = WidgetRecipe(
                id: recipe.id, title: recipe.displayName, emoji: recipe.category.icon, imageSize: imageData?.count
            )
            widgetRecipes.append(widgetRecipe)
            guard let imageData, let url = WidgetStorage.imageURL(for: recipe.id) else { continue }
            let isCurrent = previousSizes[recipe.id] == imageData.count
                && FileManager.default.fileExists(atPath: url.path(percentEncoded: false))
            if !isCurrent, let thumbnail = await thumbnail(of: imageData) {
                try? thumbnail.write(to: url, options: .atomic)
            }
        }
        removeUnusedImages(keeping: Set(widgetRecipes.filter(\.hasImage).map(\.id)), in: imagesURL)

        // The shopping list may have changed while the photos were made.
        snapshot = WidgetSnapshot(recipes: widgetRecipes, shopping: WidgetSnapshot.load().shopping)
        snapshot.save()
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetKind.recipeOfTheDay)
    }

    static func writeShopping(_ items: [WidgetShoppingItem]) {
        guard WidgetStorage.snapshotURL != nil else { return }
        var snapshot = WidgetSnapshot.load()
        guard snapshot.shopping != items else { return }
        snapshot.shopping = items
        snapshot.save()
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetKind.shoppingList)
    }

    /// The shopping list as the widget shows it: grouped by aisle when the list is.
    static func shoppingItems(of store: ShoppingStore, groupedByAisle: Bool) -> [WidgetShoppingItem] {
        let items = groupedByAisle ? ShoppingAisleSection.sections(for: store.items).flatMap(\.items) : store.items
        return items.map { WidgetShoppingItem(id: $0.id, text: $0.text, isChecked: store.isChecked($0)) }
    }

    /// A small JPEG of the photo, made away from the main thread.
    private static func thumbnail(of data: Data) async -> Data? {
        let side = imagePixels
        return await Task.detached(priority: .utility) {
            guard let image = UIImage(data: data) else { return nil }
            let scale = min(1, side / max(image.size.width, image.size.height))
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            return image.preparingThumbnail(of: size)?.jpegData(compressionQuality: 0.8)
        }.value
    }

    private static func removeUnusedImages(keeping ids: Set<UUID>, in folder: URL) {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        for file in files {
            let id = UUID(uuidString: file.deletingPathExtension().lastPathComponent)
            if id.map({ !ids.contains($0) }) ?? true {
                try? FileManager.default.removeItem(at: file)
            }
        }
    }
}
