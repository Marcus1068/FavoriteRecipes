import CoreGraphics
import ImageIO

/// Finds the foods in a photo. Tests and UI tests use a fake with fixed results.
protocol GroceryRecognizing {
    func groceries(in image: CGImage, orientation: CGImagePropertyOrientation) async throws -> [GroceryCandidate]
}
