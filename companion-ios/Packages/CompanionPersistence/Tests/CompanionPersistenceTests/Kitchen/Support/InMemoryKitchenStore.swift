@testable import CompanionPersistence
import SwiftData

/// Runs persistence tests against a fresh in-memory container.
///
/// Isolation: everything here, and every suite that uses it, is `@MainActor`. `ModelContainer` and `ModelContext`
/// are not `Sendable`, so each test creates, uses and drops its own container and contexts on the main actor and
/// never hands them to another isolation domain.
@MainActor
enum InMemoryKitchenStore {
    /// Runs the body with a new empty in-memory container; the container lives until the body returns.
    ///
    /// The container is created before the body runs, so records made inside the body always have a loaded
    /// container (SwiftData needs one when a model object is made).
    static func run(_ body: (ModelContainer) throws -> Void) throws {
        let container = try PersistenceContainer.makeInMemoryContainer()
        try body(container)
    }

    /// Writes the value as a new record in one context and saves, then reads every record of that type in a fresh
    /// context and maps each back to the domain.
    static func roundTrip<Record: DomainMappedRecord>(
        _ value: Record.DomainValue, as recordType: Record.Type
    ) throws -> [Record.DomainValue] {
        var fetched: [Record.DomainValue] = []
        try run { container in
            let writer = ModelContext(container)
            writer.insert(Record(from: value))
            try writer.save()
            let reader = ModelContext(container)
            fetched = try reader.fetch(FetchDescriptor<Record>()).map { record in record.toDomain() }
        }
        return fetched
    }
}
