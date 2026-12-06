import CompanionDomain
@testable import CompanionPersistence
import Foundation
import SwiftData
import Testing

/// The migration plan, and a migration from the kitchen schema to a test-only second version.
///
/// A migration needs a store that outlives its container, so these tests use a store file in a fresh temporary
/// folder (never synced: `cloudKitDatabase: .none`) and delete it afterwards. Runs on the main actor.
@MainActor
@Suite("Kitchen schema migration")
struct KitchenMigrationTests {
    @Test("The kitchen schema is version 1.0.0 and lists every kitchen model")
    func kitchenSchemaVersion() {
        #expect(KitchenSchemaV1.versionIdentifier == Schema.Version(1, 0, 0))
        let names = Schema(versionedSchema: KitchenSchemaV1.self).entities.map(\.name).sorted()
        #expect(
            names == [
                "IngredientRecord", "MealPlanEntryRecord", "NutritionTargetRecord", "PantryAdjustmentRecord",
                "PantryItemRecord", "PersonRecord", "RecipeIngredientRecord", "RecipeRecord", "ShoppingListItemRecord",
            ])
    }

    @Test("The migration plan starts with the kitchen schema and has no stages yet")
    func planStartsWithKitchenSchema() {
        let schemas = CompanionMigrationPlan.schemas.map { schema in ObjectIdentifier(schema) }
        #expect(schemas == [ObjectIdentifier(KitchenSchemaV1.self)])
        #expect(CompanionMigrationPlan.stages.isEmpty)
        #expect(CompanionMigrationPlan.currentSchema.entities.count == KitchenSchemaV1.models.count)
    }

    @Test("A kitchen store migrates to a dummy second version and keeps its records")
    func migratesToDummySecondVersion() throws {
        let folder = FileManager.default.temporaryDirectory.appending(
            path: "companion-migration-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let storeURL = folder.appending(path: "Migration.store", directoryHint: .notDirectory)

        try writeVersionOneStore(at: storeURL)

        let schema = Schema(versionedSchema: DummyFeatureSchemaV2.self)
        let configuration = ModelConfiguration(schema: schema, url: storeURL, cloudKitDatabase: .none)
        let container = try ModelContainer(
            for: schema, migrationPlan: DummyMigrationPlan.self, configurations: configuration)
        let context = ModelContext(container)

        let ingredients = try context.fetch(FetchDescriptor<IngredientRecord>()).map { record in record.toDomain() }
        #expect(ingredients == [KitchenSamples.coriander])
        let lines = try context.fetch(FetchDescriptor<RecipeIngredientRecord>())
        #expect(lines.map { record in record.toDomain() } == [KitchenSamples.corianderInDal])
        #expect(lines.first?.recipe?.identifier == KitchenSamples.dal.id.rawValue)

        context.insert(DummyNoteRecord(text: "Added by the dummy feature"))
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<DummyNoteRecord>()) == 1)
    }

    /// Writes a version 1 store with a recipe, an ingredient and a linked line; its container is released on return,
    /// before the migration opens the same file.
    private func writeVersionOneStore(at storeURL: URL) throws {
        let schema = Schema(versionedSchema: KitchenSchemaV1.self)
        let configuration = ModelConfiguration(schema: schema, url: storeURL, cloudKitDatabase: .none)
        let container = try ModelContainer(
            for: schema, migrationPlan: CompanionMigrationPlan.self, configurations: configuration)
        let context = ModelContext(container)
        context.insert(RecipeRecord(from: KitchenSamples.dal))
        context.insert(IngredientRecord(from: KitchenSamples.coriander))
        let line = RecipeIngredientRecord(from: KitchenSamples.corianderInDal)
        context.insert(line)
        try line.resolveRelationships(in: context)
        try context.save()
    }
}
