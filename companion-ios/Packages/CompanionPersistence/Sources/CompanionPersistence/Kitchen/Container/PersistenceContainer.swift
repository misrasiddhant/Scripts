import Foundation
import SwiftData

/// Why a container could not be made.
public enum PersistenceContainerError: Error, Equatable, Sendable {
    /// The App Group container is not available, usually because the running target lacks the App Group
    /// entitlement for the given identifier.
    case appGroupUnavailable(identifier: String)
}

/// Makes the SwiftData containers the app, the widgets and the tests use.
///
/// Both containers open the newest schema in `CompanionMigrationPlan` and migrate older stores through its stages.
/// Create a container before creating any record: SwiftData needs a loaded container that knows a model type when
/// an object of that type is made.
///
/// Entitlements are not set here. The app target (FND7) adds the iCloud entitlement with CloudKit and the
/// container `PersistenceConstants.cloudKitContainerIdentifier`, the App Group entitlement with
/// `PersistenceConstants.appGroupIdentifier` (also on the widget extension, FND10), and the Background Modes
/// remote-notification capability that CloudKit sync needs. Without them `makeProductionContainer()` throws.
public enum PersistenceContainer {
    /// The container for the app and its widgets: the store sits in the App Group container and syncs to the
    /// private CloudKit database.
    public static func makeProductionContainer() throws -> ModelContainer {
        let schema = CompanionMigrationPlan.currentSchema
        let storeURL = try productionStoreURL()
        let configuration = ModelConfiguration(
            schema: schema,
            url: storeURL,
            cloudKitDatabase: .private(PersistenceConstants.cloudKitContainerIdentifier)
        )
        return try ModelContainer(
            for: schema, migrationPlan: CompanionMigrationPlan.self, configurations: configuration)
    }

    /// The store file inside the App Group container, creating its folder when needed.
    public static func productionStoreURL() throws -> URL {
        let fileManager = FileManager.default
        guard
            let groupURL = fileManager.containerURL(
                forSecurityApplicationGroupIdentifier: PersistenceConstants.appGroupIdentifier)
        else {
            throw PersistenceContainerError.appGroupUnavailable(identifier: PersistenceConstants.appGroupIdentifier)
        }
        let directory = groupURL.appending(path: PersistenceConstants.storeDirectoryPath, directoryHint: .isDirectory)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appending(path: PersistenceConstants.storeFileName, directoryHint: .notDirectory)
    }

    /// A fresh, empty container held in memory and never synced, for tests and previews.
    public static func makeInMemoryContainer() throws -> ModelContainer {
        let schema = CompanionMigrationPlan.currentSchema
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        return try ModelContainer(
            for: schema, migrationPlan: CompanionMigrationPlan.self, configurations: configuration)
    }
}
