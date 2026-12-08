import CoreGraphics
import Foundation
import ImageIO
import Testing
import UIKit
@testable import FavoriteRecipes

struct GroceryCandidateListTests {
    @Test func dropsEmptyNamesAndDuplicates() {
        let candidates = GroceryCandidateList.candidates(from: ["Tomatoes", "  ", "tomatoes", " Basil ", "Bread"])
        #expect(candidates.map(\.name) == ["Tomatoes", "Basil", "Bread"])
        #expect(candidates.allSatisfy { $0.count == 0 })
        #expect(candidates.allSatisfy { $0.isSelected })
    }

    @Test func linesHaveTheCountOnlyWhenCounted() {
        #expect(GroceryCandidate(name: "apples", count: 4).shoppingLine == "4 apples")
        #expect(GroceryCandidate(name: "rice", count: 0).shoppingLine == "rice")
        #expect(GroceryCandidate(name: "   ", count: 2).shoppingLine == nil)
    }

    @Test func entryHoldsOnlySelectedNamedCandidates() throws {
        let id = UUID()
        let candidates = [
            GroceryCandidate(name: "tomatoes", count: 3),
            GroceryCandidate(name: "cheese", count: 1, isSelected: false),
            GroceryCandidate(name: "", count: 1),
            GroceryCandidate(name: "basil")
        ]
        let entry = try #require(GroceryCandidateList.shoppingRecipe(from: candidates, title: "Photo", id: id))
        #expect(entry.id == id)
        #expect(entry.title == "Photo")
        #expect(entry.servings == nil)
        #expect(entry.ingredients.map(\.original) == ["3 tomatoes", "basil"])
        #expect(entry.ingredients.first?.amount == 3)
    }

    @Test func noEntryWithoutSelection() {
        let candidates = [GroceryCandidate(name: "tomatoes", isSelected: false)]
        #expect(GroceryCandidateList.shoppingRecipe(from: candidates, title: "Photo") == nil)
    }
}

/// Answers with fixed foods or fails, to drive the model without Apple Intelligence.
private struct StubRecognizer: GroceryRecognizing {
    var result: Result<[GroceryCandidate], Error>

    func groceries(in image: CGImage, orientation: CGImagePropertyOrientation) async throws -> [GroceryCandidate] {
        try result.get()
    }
}

private struct RecognitionFailure: Error {}

/// A small image as JPEG data, for the model to decode.
private func photoData() throws -> Data {
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8))
    let image = renderer.image { context in
        UIColor.red.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
    }
    return try #require(image.jpegData(compressionQuality: 0.8))
}

struct PhotoShoppingModelTests {
    @Test func showsRecognizedFoodsForReview() async throws {
        let model = PhotoShoppingModel(recognizer: StubRecognizer(result: .success([
            GroceryCandidate(name: "tomatoes", count: 3)
        ])))
        await model.recognize(imageData: try photoData())
        #expect(model.phase == .review)
        #expect(model.canAdd)
        #expect(model.shoppingRecipe()?.ingredients.map(\.original) == ["3 tomatoes"])
    }

    @Test func saysSoWhenNothingWasFound() async throws {
        let model = PhotoShoppingModel(recognizer: StubRecognizer(result: .success([])))
        await model.recognize(imageData: try photoData())
        #expect(model.phase == .nothingFound)
        #expect(!model.canAdd)

        model.addCandidate()
        #expect(model.phase == .review)
        #expect(!model.canAdd)
        model.candidates[0].name = "milk"
        #expect(model.canAdd)
    }

    @Test func failsForAnErrorOrDataThatIsNoImage() async throws {
        let failing = PhotoShoppingModel(recognizer: StubRecognizer(result: .failure(RecognitionFailure())))
        await failing.recognize(imageData: try photoData())
        #expect(failing.phase == .failed)

        let noImage = PhotoShoppingModel(recognizer: StubRecognizer(result: .success([])))
        await noImage.recognize(imageData: Data("text".utf8))
        #expect(noImage.phase == .failed)
    }

    @Test func titlesTheEntryWithTheDate() async throws {
        let model = PhotoShoppingModel(recognizer: StubRecognizer(result: .success([GroceryCandidate(name: "bread")])))
        await model.recognize(imageData: try photoData())
        let date = Date(timeIntervalSince1970: 1_765_000_000)
        let entry = try #require(model.shoppingRecipe(on: date))
        #expect(entry.title == GroceryCandidateList.title(for: date))
        #expect(entry.title.contains(date.formatted(date: .abbreviated, time: .omitted)))
    }
}
