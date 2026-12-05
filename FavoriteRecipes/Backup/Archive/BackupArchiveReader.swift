import Foundation

/// Reads a backup file away from the main actor.
///
/// A backup that was unpacked and packed again in the Finder has everything one folder deeper;
/// the reader finds the manifest there too.
actor BackupArchiveReader {
    private let zip: ZipReader
    /// The folder the manifest is in, `""` for a backup as the app wrote it.
    private let root: String
    private let decoder = BackupFormat.decoder()
    let manifest: BackupManifest

    init(url: URL) throws {
        let zip: ZipReader
        do {
            zip = try ZipReader(url: url, maximumEntrySize: BackupFormat.maximumEntrySize)
        } catch let error as ZipError {
            throw BackupError(error)
        } catch {
            throw BackupError.unreadable
        }
        guard let manifestEntry = zip.entries
            .filter({ $0.path.hasSuffix(BackupFormat.manifestFile) && !$0.path.hasPrefix("__MACOSX/") })
            .min(by: { $0.path.count < $1.path.count }),
              manifestEntry.path.split(separator: "/").count <= 2
        else { throw BackupError.notABackup }

        let manifest: BackupManifest
        do {
            manifest = try BackupFormat.decoder().decode(BackupManifest.self, from: zip.contents(of: manifestEntry))
        } catch {
            throw BackupError.notABackup
        }
        guard manifest.format == BackupFormat.formatName else { throw BackupError.notABackup }
        guard manifest.version <= BackupFormat.currentVersion else { throw BackupError.newerVersion }
        self.zip = zip
        self.manifest = manifest
        root = String(manifestEntry.path.dropLast(BackupFormat.manifestFile.count))
    }

    /// Every recipe in the backup, without its files.
    func recipes() throws -> [BackupArchiveRecipe] {
        let prefix = root + BackupFormat.recipesFolder
        return try zip.entries
            .filter { $0.path.hasPrefix(prefix) && $0.path.hasSuffix("/" + BackupFormat.recipeFile) }
            .map { entry in
                let folder = String(entry.path.dropLast(BackupFormat.recipeFile.count))
                do {
                    let recipe = try decoder.decode(BackupRecipe.self, from: zip.contents(of: entry))
                    return BackupArchiveRecipe(folder: folder, recipe: recipe)
                } catch {
                    throw BackupError(error)
                }
            }
    }

    /// The photo, ingredients photo and PDF of a recipe.
    func images(for recipe: BackupArchiveRecipe) throws -> BackupImages {
        BackupImages(
            photo: try file(recipe.recipe.photoFile, in: recipe.folder),
            ingredientsImage: try file(recipe.recipe.ingredientsImageFile, in: recipe.folder),
            ingredientsPDF: try file(recipe.recipe.ingredientsPDFFile, in: recipe.folder)
        )
    }

    /// The shopping list as the app saved it, if the backup has one.
    func shoppingList() throws -> Data? {
        guard let entry = zip.entry(at: root + BackupFormat.shoppingListFile) else { return nil }
        return try read(entry)
    }

    func settings() throws -> BackupSettings? {
        guard let entry = zip.entry(at: root + BackupFormat.settingsFile) else { return nil }
        do {
            return try decoder.decode(BackupSettings.self, from: read(entry))
        } catch {
            throw BackupError(error)
        }
    }

    private func file(_ name: String?, in folder: String) throws -> Data? {
        guard let name, !name.contains("/") else { return nil }
        guard let entry = zip.entry(at: folder + name) else { throw BackupError.damaged }
        return try read(entry)
    }

    private func read(_ entry: ZipEntry) throws -> Data {
        do {
            return try zip.contents(of: entry)
        } catch {
            throw BackupError(error)
        }
    }
}
