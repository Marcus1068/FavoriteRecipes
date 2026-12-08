import FoundationModels

/// The foods the on-device model saw in a photo. Only names: counts guessed from a photo
/// were mostly wrong, so the person sets them in the review list if needed.
@Generable
struct RecognizedGroceries {
    @Guide(description: """
        Each food that is clearly visible, once, as a short shopping list word in the person's \
        language, such as "Tomaten", "Brot" or "Schnitzel": the usual name of the food in the \
        plural form used on shopping lists, not a description of how it looks, without amounts, \
        brands or adjectives such as "fresh" or "fried". Empty when the photo shows no food.
        """)
    var items: [String]
}
