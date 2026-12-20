import SwiftUI

/// What the person has at home, for "What Can I Cook?". The list is kept for the next visit,
/// because the fridge rarely changes completely.
@Observable
final class WhatCanICookModel {
    private(set) var ingredients: [String] = []
    /// True while foods are being recognized in a photo.
    private(set) var isRecognizing = false
    /// Set when a photo showed no foods, or could not be read.
    var photoFoundNothing = false

    private let defaults: UserDefaults
    private let key: String

    init(defaults: UserDefaults = .standard, key: String = "whatCanICookIngredients") {
        self.defaults = defaults
        self.key = key
        ingredients = defaults.stringArray(forKey: key) ?? []
    }

    /// Adds what was typed; commas separate several ingredients ("Tomaten, Eier").
    /// Ingredients that are already on the list are not added again.
    func add(_ text: String) {
        let names = text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        var known = Set(ingredients.map(ShoppingAisleClassifier.fold))
        for name in names where !name.isEmpty && known.insert(ShoppingAisleClassifier.fold(name)).inserted {
            ingredients.append(name)
        }
        save()
    }

    func remove(atOffsets offsets: IndexSet) {
        ingredients.remove(atOffsets: offsets)
        save()
    }

    func removeAll() {
        ingredients.removeAll()
        save()
    }

    /// Adds the foods recognized in a photo.
    func recognize(imageData: Data, with recognizer: any GroceryRecognizing) async {
        guard let image = UIImage(data: imageData), let cgImage = image.cgImage else {
            photoFoundNothing = true
            return
        }
        isRecognizing = true
        defer { isRecognizing = false }
        let candidates = (try? await recognizer.groceries(
            in: cgImage, orientation: CGImagePropertyOrientation(image.imageOrientation)
        )) ?? []
        let names = candidates.map(\.name).filter { !$0.isEmpty }
        if names.isEmpty {
            photoFoundNothing = true
        } else {
            add(names.joined(separator: ","))
        }
    }

    /// The recipes that fit, best first.
    func matches(in recipes: [PantryRecipe]) -> [PantryMatch] {
        PantryMatcher.matches(for: ingredients, in: recipes)
    }

    private func save() {
        defaults.set(ingredients, forKey: key)
    }
}
