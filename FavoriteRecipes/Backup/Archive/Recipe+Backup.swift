import Foundation

extension BackupRecipe {
    /// The recipe's values. Its files are written separately, see `BackupImages(_:)`.
    init(_ recipe: Recipe) {
        self.init(
            id: recipe.id,
            name: recipe.name,
            category: recipe.category.rawValue,
            createdAt: recipe.createdAt,
            isFavorite: recipe.isFavorite,
            rating: recipe.rating,
            tags: recipe.tags,
            ingredientsType: recipe.ingredientsType.rawValue,
            ingredientsText: recipe.ingredientsText,
            instructions: recipe.instructions,
            notes: recipe.notes,
            sourceURLString: recipe.sourceURLString,
            servings: recipe.servings,
            prepMinutes: recipe.prepMinutes,
            cookMinutes: recipe.cookMinutes,
            cookHistory: recipe.cookHistory.map { CookEntry(id: $0.id, date: $0.date, note: $0.note) }
        )
    }
}

extension BackupImages {
    /// The recipe's files. Reading them loads them from disk, so do it for one recipe at a time.
    init(_ recipe: Recipe) {
        self.init(photo: recipe.recipeImageData,
                  ingredientsImage: recipe.ingredientsImageData,
                  ingredientsPDF: recipe.ingredientsPDFData)
    }
}

extension Recipe {
    /// A new recipe from a backup, with the backup's id.
    static func restored(from backup: BackupRecipe, images: BackupImages) -> Recipe {
        let recipe = Recipe()
        recipe.id = backup.id
        recipe.restore(backup, images: images)
        return recipe
    }

    /// Takes over every value from a backup except the id.
    ///
    /// A backup is a file like any other and could have been edited, so values the app does not
    /// know fall back to safe ones. Texts stay exactly as they were, so restoring a backup twice
    /// finds the recipes unchanged.
    func restore(_ backup: BackupRecipe, images: BackupImages) {
        name = backup.name
        category = RecipeCategory(rawValue: backup.category) ?? .fallback
        createdAt = backup.createdAt
        isFavorite = backup.isFavorite
        rating = min(5, max(0, backup.rating))
        tags = Array(backup.tags.prefix(100))
        ingredientsType = IngredientsType(rawValue: backup.ingredientsType) ?? .text
        ingredientsText = backup.ingredientsText
        instructions = backup.instructions
        notes = backup.notes
        sourceURLString = backup.sourceURLString
        servings = backup.servings.map { min(1_000, max(0, $0)) }
        prepMinutes = backup.prepMinutes.map { min(100_000, max(0, $0)) }
        cookMinutes = backup.cookMinutes.map { min(100_000, max(0, $0)) }
        cookHistory = backup.cookHistory.map { CookEntry(id: $0.id, date: $0.date, note: $0.note) }
        recipeImageData = images.photo
        ingredientsImageData = images.ingredientsImage
        ingredientsPDFData = images.ingredientsPDF
    }
}
