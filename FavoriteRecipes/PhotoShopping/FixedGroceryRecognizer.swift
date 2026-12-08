import CoreGraphics
import ImageIO

/// Answers with fixed foods, for UI tests and devices in UI-test mode.
struct FixedGroceryRecognizer: GroceryRecognizing {
    var names = ["tomatoes", "mozzarella", "basil", "baguette"]

    func groceries(in image: CGImage, orientation: CGImagePropertyOrientation) async throws -> [GroceryCandidate] {
        GroceryCandidateList.candidates(from: names)
    }
}
