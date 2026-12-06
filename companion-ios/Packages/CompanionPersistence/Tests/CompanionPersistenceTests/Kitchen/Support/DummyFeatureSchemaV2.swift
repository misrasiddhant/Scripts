@testable import CompanionPersistence
import SwiftData

/// A test-only model that stands in for a later feature's first model (for example a to-do).
@Model
final class DummyNoteRecord {
    /// The note text.
    var text: String = ""

    /// Creates a note.
    init(text: String) {
        self.text = text
    }
}

/// A test-only second schema version, built the way a later feature builds its step: every model of the previous
/// version plus the feature's new models.
enum DummyFeatureSchemaV2: VersionedSchema {
    /// Version 2.0.0.
    static var versionIdentifier: Schema.Version {
        Schema.Version(2, 0, 0)
    }

    /// The kitchen models plus the dummy note.
    static var models: [any PersistentModel.Type] {
        KitchenSchemaV1.models + [DummyNoteRecord.self]
    }
}

/// A test-only migration plan shaped like `CompanionMigrationPlan` after one feature step has been appended.
enum DummyMigrationPlan: SchemaMigrationPlan {
    /// The kitchen version, then the dummy version.
    static var schemas: [any VersionedSchema.Type] {
        [KitchenSchemaV1.self, DummyFeatureSchemaV2.self]
    }

    /// One lightweight stage, because the dummy version only adds an entity.
    static var stages: [MigrationStage] {
        [.lightweight(fromVersion: KitchenSchemaV1.self, toVersion: DummyFeatureSchemaV2.self)]
    }
}
