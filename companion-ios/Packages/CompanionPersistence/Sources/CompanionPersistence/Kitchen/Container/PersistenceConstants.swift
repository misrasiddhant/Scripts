/// Identifiers and names for where the store lives and where it syncs.
public enum PersistenceConstants {
    /// The App Group shared by the app and its widgets, so both open the same store.
    ///
    /// Placeholder: set it to the real App Group identifier when the app target is created (FND7). It must match
    /// the App Group entitlement of the app and of the widget extension.
    public static let appGroupIdentifier = "group.com.companion.app"

    /// The iCloud container the store syncs to, in its private database.
    ///
    /// Placeholder: set it to the real iCloud container identifier when the app target is created (FND7). It must
    /// match the iCloud (CloudKit) entitlement of the app.
    public static let cloudKitContainerIdentifier = "iCloud.com.companion.app"

    /// The folder inside the App Group container that holds the store, following the usual Library layout.
    public static let storeDirectoryPath = "Library/Application Support"

    /// The file name of the store.
    public static let storeFileName = "Companion.store"
}
