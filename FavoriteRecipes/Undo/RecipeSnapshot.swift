import Foundation

/// A copy of everything stored in a recipe, so a deleted recipe can be brought back.
struct RecipeSnapshot {
    let id: UUID
    let name: String
    let category: RecipeCategory
    let recipeImageData: Data?
    let isFavorite: Bool
    let ingredientsType: IngredientsType
    let ingredientsImageData: Data?
    let ingredientsPDFData: Data?
    let ingredientsText: String?
    let createdAt: Date
    let instructions: String?
    let servings: Int?
    let prepMinutes: Int?
    let cookMinutes: Int?
    let sourceURLString: String?
    let notes: String?
    let rating: Int
    let tags: [String]
    let cookHistoryData: Data?

    init(_ recipe: Recipe) {
        id = recipe.id
        name = recipe.name
        category = recipe.category
        recipeImageData = recipe.recipeImageData
        isFavorite = recipe.isFavorite
        ingredientsType = recipe.ingredientsType
        ingredientsImageData = recipe.ingredientsImageData
        ingredientsPDFData = recipe.ingredientsPDFData
        ingredientsText = recipe.ingredientsText
        createdAt = recipe.createdAt
        instructions = recipe.instructions
        servings = recipe.servings
        prepMinutes = recipe.prepMinutes
        cookMinutes = recipe.cookMinutes
        sourceURLString = recipe.sourceURLString
        notes = recipe.notes
        rating = recipe.rating
        tags = recipe.tags
        cookHistoryData = recipe.cookHistoryData
    }

    /// A new, unsaved recipe with the same contents and the same id.
    func makeRecipe() -> Recipe {
        let recipe = Recipe(name: name, category: category, isFavorite: isFavorite)
        recipe.id = id
        recipe.recipeImageData = recipeImageData
        recipe.ingredientsType = ingredientsType
        recipe.ingredientsImageData = ingredientsImageData
        recipe.ingredientsPDFData = ingredientsPDFData
        recipe.ingredientsText = ingredientsText
        recipe.createdAt = createdAt
        recipe.instructions = instructions
        recipe.servings = servings
        recipe.prepMinutes = prepMinutes
        recipe.cookMinutes = cookMinutes
        recipe.sourceURLString = sourceURLString
        recipe.notes = notes
        recipe.rating = rating
        recipe.tags = tags
        recipe.cookHistoryData = cookHistoryData
        return recipe
    }

    /// Puts back what the editor can change, e.g. when editing is cancelled.
    /// The cooking history is kept: it is changed in its own sheet, outside the editor's cancel.
    func restore(into recipe: Recipe) {
        // Only changed values are written, so an untouched recipe is not marked as edited.
        func put<Value: Equatable>(_ keyPath: ReferenceWritableKeyPath<Recipe, Value>, _ value: Value) {
            if recipe[keyPath: keyPath] != value { recipe[keyPath: keyPath] = value }
        }
        put(\.name, name)
        put(\.category, category)
        put(\.recipeImageData, recipeImageData)
        put(\.isFavorite, isFavorite)
        put(\.ingredientsType, ingredientsType)
        put(\.ingredientsImageData, ingredientsImageData)
        put(\.ingredientsPDFData, ingredientsPDFData)
        put(\.ingredientsText, ingredientsText)
        put(\.instructions, instructions)
        put(\.servings, servings)
        put(\.prepMinutes, prepMinutes)
        put(\.cookMinutes, cookMinutes)
        put(\.sourceURLString, sourceURLString)
        put(\.notes, notes)
        put(\.rating, rating)
        put(\.tags, tags)
    }

    /// Whether the recipe still has everything the editor can change as it was.
    func hasSameEditableContent(as recipe: Recipe) -> Bool {
        recipe.name == name && recipe.category == category && recipe.isFavorite == isFavorite
            && recipe.ingredientsType == ingredientsType && recipe.ingredientsText == ingredientsText
            && recipe.instructions == instructions && recipe.servings == servings
            && recipe.prepMinutes == prepMinutes && recipe.cookMinutes == cookMinutes
            && recipe.sourceURLString == sourceURLString && recipe.notes == notes
            && recipe.rating == rating && recipe.tags == tags
            && recipe.recipeImageData == recipeImageData
            && recipe.ingredientsImageData == ingredientsImageData
            && recipe.ingredientsPDFData == ingredientsPDFData
    }
}
