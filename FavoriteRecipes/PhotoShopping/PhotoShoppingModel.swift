import Foundation
import SwiftUI

/// Recognizes the foods in a photo and keeps the person's edits until they go on the shopping list.
@Observable
final class PhotoShoppingModel {
    enum Phase: Equatable {
        case recognizing, review, nothingFound, failed
    }

    private(set) var phase = Phase.recognizing
    var candidates: [GroceryCandidate] = []
    private let recognizer: any GroceryRecognizing

    init(recognizer: any GroceryRecognizing) {
        self.recognizer = recognizer
    }

    /// True when at least one selected candidate has a name.
    var canAdd: Bool {
        candidates.contains { $0.isSelected && $0.shoppingLine != nil }
    }

    func recognize(imageData: Data) async {
        phase = .recognizing
        guard let image = UIImage(data: imageData), let cgImage = image.cgImage else {
            phase = .failed
            return
        }
        do {
            candidates = try await recognizer.groceries(
                in: cgImage, orientation: CGImagePropertyOrientation(image.imageOrientation)
            )
            phase = candidates.isEmpty ? .nothingFound : .review
        } catch {
            phase = .failed
        }
    }

    /// Adds an empty row to type a food the photo missed.
    func addCandidate() {
        candidates.append(GroceryCandidate(name: ""))
        phase = .review
    }

    func removeCandidates(at offsets: IndexSet) {
        candidates.remove(atOffsets: offsets)
    }

    /// The selected foods as an entry for the shopping list, titled with the date.
    func shoppingRecipe(on date: Date = .now) -> ShoppingRecipe? {
        GroceryCandidateList.shoppingRecipe(from: candidates, title: GroceryCandidateList.title(for: date))
    }
}
