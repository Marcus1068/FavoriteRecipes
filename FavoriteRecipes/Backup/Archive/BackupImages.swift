import Foundation

/// The files of a recipe: its photo, and the ingredients as a photo or PDF.
nonisolated struct BackupImages: Equatable, Sendable {
    var photo: Data?
    var ingredientsImage: Data?
    var ingredientsPDF: Data?
}
