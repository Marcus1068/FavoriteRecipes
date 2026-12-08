import Foundation

/// Adding foods from a photo to the shopping list. Needs iOS 27 and Apple Intelligence.
enum PhotoShopping {
    /// The recognizer for this device, or `nil` when the feature is not available here.
    static func makeRecognizer() -> (any GroceryRecognizing)? {
        if UITestSupport.isActive {
            return UITestSupport.makeGroceryRecognizer()
        }
        if #available(iOS 27.0, *), GroceryRecognizer.isAvailable {
            return GroceryRecognizer()
        }
        return nil
    }
}
