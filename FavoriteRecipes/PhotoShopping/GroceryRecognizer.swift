import CoreGraphics
import Foundation
import FoundationModels
import ImageIO

/// Asks the on-device Apple Intelligence model which foods a photo shows. The photo stays on the device.
@available(iOS 27.0, *)
struct GroceryRecognizer: GroceryRecognizing {

    /// False on devices without Apple Intelligence, or while it is turned off or downloading.
    static var isAvailable: Bool {
        SystemLanguageModel.default.isAvailable
    }

    func groceries(in image: CGImage, orientation: CGImagePropertyOrientation) async throws -> [GroceryCandidate] {
        let session = LanguageModelSession(instructions: Self.instructions)
        let response = try await session.respond(generating: RecognizedGroceries.self) {
            "List the foods you can see in this photo, for a shopping list."
            Attachment(image, orientation: orientation)
        }
        return GroceryCandidateList.candidates(from: response.content.items)
    }

    private static var instructions: String {
        var lines = [
            "You look at a photo of a table with food and list the foods on it for a shopping list.",
            "List only foods and drinks you can clearly see. Never guess hidden ingredients "
                + "and never add foods that are not in the photo.",
            "For a prepared dish, list only the separate foods you can clearly see in it or next to it.",
            "Ignore plates, cutlery, glasses, tableware, furniture, people and decoration.",
            "List each food once.",
            "You MUST write the names in \(languageName)."
        ]
        let locale = Locale.current
        if !Locale.Language(identifier: "en_US").isEquivalent(to: locale.language) {
            lines.insert("The person's locale is \(locale.identifier).", at: 0)
        }
        return lines.joined(separator: "\n")
    }

    /// The person's language in English, such as "German", for the instructions.
    private static var languageName: String {
        let code = Locale.current.language.languageCode?.identifier ?? "en"
        return Locale(identifier: "en").localizedString(forLanguageCode: code) ?? "English"
    }
}
