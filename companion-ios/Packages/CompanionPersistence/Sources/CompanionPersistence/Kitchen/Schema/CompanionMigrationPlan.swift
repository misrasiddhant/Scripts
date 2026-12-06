import SwiftData

/// The migration plan for the whole store: every schema version, oldest first, and one stage between neighbours.
///
/// ## Adding a schema step (for a later feature)
///
/// Each feature adds exactly one step, in its own persistence folder, and appends it here. Steps are listed in merge
/// order; if two parallel stacks both add a step, whichever merges second renumbers its step when it rebases.
///
/// 1. In the feature's folder (for example `Todos/Schema/`), declare the next version. It lists every model of the
///    previous version plus the feature's new models:
///
///    ```swift
///    public enum SchemaV2Todos: VersionedSchema {
///        public static var versionIdentifier: Schema.Version { Schema.Version(2, 0, 0) }
///        public static var models: [any PersistentModel.Type] { KitchenSchemaV1.models + [TodoItemRecord.self] }
///    }
///    ```
///
/// 2. Append the version to `schemas` and a stage to `stages`. Adding entities, or optional or defaulted attributes,
///    is a lightweight stage, which is the only kind CloudKit-synced stores should need:
///
///    ```swift
///    public static var schemas: [any VersionedSchema.Type] { [KitchenSchemaV1.self, SchemaV2Todos.self] }
///    public static var stages: [MigrationStage] {
///        [.lightweight(fromVersion: KitchenSchemaV1.self, toVersion: SchemaV2Todos.self)]
///    }
///    ```
///
/// 3. Add a migration test from the previous version to the new one, like `KitchenMigrationTests` (which migrates
///    V1 to a test-only dummy V2 with the same pattern).
///
/// `currentSchema` always follows the last entry of `schemas`, so the container factory needs no change.
///
/// This file lives in the kitchen folder because the kitchen schema is the first step, so step 2 edits a file
/// outside the feature's own folder: each module that adds a schema step needs this file in its boundary.
public enum CompanionMigrationPlan: SchemaMigrationPlan {
    /// Every schema version, oldest first.
    public static var schemas: [any VersionedSchema.Type] {
        [KitchenSchemaV1.self]
    }

    /// One stage between each pair of neighbouring versions; none while there is only one version.
    public static var stages: [MigrationStage] {
        []
    }

    /// The schema of the newest version, which every container opens with.
    public static var currentSchema: Schema {
        Schema(versionedSchema: schemas.last ?? KitchenSchemaV1.self)
    }
}
