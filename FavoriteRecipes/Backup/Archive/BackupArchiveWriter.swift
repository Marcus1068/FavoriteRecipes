import Foundation

/// Writes a backup file away from the main actor, one recipe at a time.
actor BackupArchiveWriter {
    private let zip: ZipWriter
    private let encoder = BackupFormat.encoder()

    init(url: URL, date: Date) throws {
        zip = try ZipWriter(url: url, date: date)
    }

    func add(manifest: BackupManifest) throws {
        try zip.add(path: BackupFormat.manifestFile, data: encoder.encode(manifest), compress: true)
    }

    /// Adds a recipe and its files. The recipe's file names are filled in here.
    func add(_ recipe: BackupRecipe, images: BackupImages) throws {
        var recipe = recipe
        let folder = BackupFormat.recipesFolder + recipe.id.uuidString + "/"
        recipe.photoFile = try addFile(images.photo, named: "photo", in: folder)
        recipe.ingredientsImageFile = try addFile(images.ingredientsImage, named: "ingredients", in: folder)
        recipe.ingredientsPDFFile = try addFile(images.ingredientsPDF, named: "ingredients",
                                                extension: "pdf", in: folder)
        try zip.add(path: folder + BackupFormat.recipeFile, data: encoder.encode(recipe), compress: true)
    }

    func add(shoppingList: Data) throws {
        try zip.add(path: BackupFormat.shoppingListFile, data: shoppingList, compress: true)
    }

    func add(settings: BackupSettings) throws {
        try zip.add(path: BackupFormat.settingsFile, data: encoder.encode(settings), compress: true)
    }

    func finish() throws {
        try zip.finish()
    }

    private func addFile(_ data: Data?, named name: String, extension fileExtension: String? = nil,
                         in folder: String) throws -> String? {
        guard let data, !data.isEmpty else { return nil }
        let fileName = name + "." + (fileExtension ?? BackupFormat.imageExtension(for: data))
        // Photos and PDFs are compressed already; deflating them again only costs time.
        try zip.add(path: folder + fileName, data: data, compress: false)
        return fileName
    }
}
