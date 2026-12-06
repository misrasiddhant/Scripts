@testable import CompanionPersistence
import Foundation
import SwiftData
import Testing

/// The kitchen schema follows the CloudKit rules in `CloudKitSchemaChecklist`.
///
/// Relationship rules are checked by reflecting over the SwiftData `Schema` built from `KitchenSchemaV1`. Rules with
/// no dependable runtime view are checked by scanning the model source files: SwiftData's reflection of uniqueness
/// is deliberately not used (so this test cannot break the build if that API differs), and "has a default value" is
/// not visible at runtime at all. The source scan finds the files from this file's `#filePath`, so it needs the
/// package sources on disk, as `swift test` and simulator runs have. The remaining rules are on the checklist for
/// review. Runs on the main actor.
@MainActor
@Suite("Kitchen schema follows the CloudKit rules")
struct KitchenSchemaValidationTests {
    /// A model source file and its text.
    private struct ModelSource {
        let name: String
        let text: String
    }

    private let schema = Schema(versionedSchema: KitchenSchemaV1.self)

    @Test("The schema has one entity per kitchen model and relationships to check")
    func schemaHasEntitiesAndRelationships() {
        #expect(schema.entities.count == KitchenSchemaV1.models.count)
        let relationshipCount = schema.entities.reduce(0) { total, entity in total + entity.relationships.count }
        #expect(relationshipCount == 18)
    }

    @Test("Every relationship is optional")
    func everyRelationshipIsOptional() {
        for entity in schema.entities {
            for relationship in entity.relationships {
                #expect(relationship.isOptional, "\(entity.name).\(relationship.name) must be optional")
            }
        }
    }

    @Test("No relationship uses the deny delete rule")
    func noRelationshipDenies() {
        for entity in schema.entities {
            for relationship in entity.relationships {
                #expect(relationship.deleteRule != .deny, "\(entity.name).\(relationship.name) must not deny")
            }
        }
    }

    @Test("Every relationship's destination has a relationship back")
    func everyRelationshipHasACounterpart() {
        var entitiesByName: [String: Schema.Entity] = [:]
        for entity in schema.entities {
            entitiesByName[entity.name] = entity
        }
        for entity in schema.entities {
            for relationship in entity.relationships {
                let destination = entitiesByName[relationship.destination]
                let pointsBack = destination?.relationships.contains { back in back.destination == entity.name }
                #expect(pointsBack == true, "\(entity.name).\(relationship.name) has no relationship back")
            }
        }
    }

    @Test("Every model is a final class marked as a SwiftData model")
    func everyModelIsAFinalModelClass() throws {
        let sources = try Self.modelSources()
        #expect(sources.count == KitchenSchemaV1.models.count)
        for source in sources {
            #expect(source.text.contains("@Model\npublic final class"), "\(source.name) must declare a final @Model")
        }
    }

    @Test("No model declares a unique constraint or a deny delete rule")
    func noForbiddenDeclarations() throws {
        let sources = try Self.modelSources()
        #expect(!sources.isEmpty)
        for source in sources {
            for fragment in CloudKitSchemaChecklist.forbiddenModelSourceFragments {
                #expect(!source.text.contains(fragment), "\(source.name) must not contain \(fragment)")
            }
        }
    }

    @Test("Every stored property has a default value and every relationship declaration names its inverse")
    func everyPropertyHasADefault() throws {
        let sources = try Self.modelSources()
        #expect(!sources.isEmpty)
        for source in sources {
            let lines = source.text.split(separator: "\n").map { line in line.trimmingCharacters(in: .whitespaces) }
            for line in lines where line.hasPrefix("public var ") || line.hasPrefix("var ") {
                #expect(line.contains(" = "), "\(source.name): \(line) needs a default value")
            }
            for line in lines where line.contains("@Relationship(") {
                #expect(line.contains("inverse:"), "\(source.name): \(line) needs an inverse")
            }
        }
    }

    /// The text of every Swift file in `Sources/CompanionPersistence/Kitchen/Models`, found from this file's path.
    private static func modelSources(testFilePath: String = #filePath) throws -> [ModelSource] {
        var folder = URL(fileURLWithPath: testFilePath).deletingLastPathComponent()
        while folder.lastPathComponent != "Tests", folder.pathComponents.count > 1 {
            folder.deleteLastPathComponent()
        }
        let modelsFolder = folder.deletingLastPathComponent()
            .appendingPathComponent("Sources/CompanionPersistence/Kitchen/Models", isDirectory: true)
        let files = try FileManager.default.contentsOfDirectory(at: modelsFolder, includingPropertiesForKeys: nil)
            .filter { file in file.pathExtension == "swift" }
            .sorted { left, right in left.lastPathComponent < right.lastPathComponent }
        return try files.map { file in
            ModelSource(name: file.lastPathComponent, text: try String(contentsOf: file, encoding: .utf8))
        }
    }
}
