#if DEBUG
import CoreData
import Foundation
import OSLog
import SwiftData

/// Creates the complete CloudKit schema in the Development environment.
///
/// CloudKit only adds the fields that a debug build has actually uploaded, so a field
/// that was never set (for example `ingredientsPDFData`) would be missing from the schema
/// that gets deployed to Production. `initializeCloudKitSchema()` uploads a record with every
/// field and deletes it again.
///
/// Launch a debug build with `-initialize-cloudkit-schema`. It uses a throwaway store in
/// the temporary directory, leaves the real store untouched and quits when it is done.
/// Afterwards deploy the schema in the CloudKit Console.
enum CloudKitSchemaInitializer {
    static let launchArgument = "-initialize-cloudkit-schema"

    private static let logger = Logger(subsystem: "de.marcus-deuss.FavoriteRecipes", category: "Storage")

    static var isRequested: Bool {
        ProcessInfo.processInfo.arguments.contains(launchArgument)
    }

    /// Creates the schema, reports the result and ends the process.
    static func runAndExit(for types: [any PersistentModel.Type]) -> Never {
        do {
            try initializeSchema(for: types)
            report("CloudKit schema initialized in Development. Deploy it in the CloudKit Console.")
            exit(0)
        } catch {
            report("CloudKit schema initialization failed: \(error)")
            exit(1)
        }
    }

    private static func initializeSchema(for types: [any PersistentModel.Type]) throws {
        guard let model = NSManagedObjectModel.makeManagedObjectModel(for: types) else {
            throw CocoaError(.coreData)
        }

        let directory = URL.temporaryDirectory.appending(path: "CloudKitSchema-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let description = NSPersistentStoreDescription(url: directory.appending(path: "Schema.store"))
        description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(
            containerIdentifier: ModelContainer.cloudKitContainerID
        )
        description.shouldAddStoreAsynchronously = false

        let container = NSPersistentCloudKitContainer(name: "Schema", managedObjectModel: model)
        container.persistentStoreDescriptions = [description]

        // Runs synchronously because `shouldAddStoreAsynchronously` is false.
        var loadError: (any Error)?
        container.loadPersistentStores { _, error in loadError = error }
        if let loadError { throw loadError }

        try container.initializeCloudKitSchema()

        for store in container.persistentStoreCoordinator.persistentStores {
            try container.persistentStoreCoordinator.remove(store)
        }
    }

    /// Writes to the log and to standard output, so a run from Terminal shows the result.
    private static func report(_ message: String) {
        logger.notice("\(message, privacy: .public)")
        print(message)
    }
}
#endif
