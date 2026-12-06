import CompanionDomain
import Foundation
import SwiftData

extension PersonRecord: DomainMappedRecord {
    /// The domain value this record stores.
    public typealias DomainValue = Person

    /// Creates a record holding every field of the person, including a new target record when the person has one.
    ///
    /// The target record is related but not inserted; inserting the person inserts it too. The safer order, used by
    /// the tests, is to insert an empty `PersonRecord()` first and then call `update(from:)`.
    public convenience init(from person: Person) {
        self.init()
        update(from: person)
    }

    /// Overwrites every stored field with the person and brings the related target record in line with it.
    ///
    /// An existing target record is updated in place; a new one is created (and inserted when this record is
    /// already in a context); a removed one is unlinked and deleted from this record's context.
    public func update(from person: Person) {
        identifier = person.id.rawValue
        name = person.name
        isHouseholdMember = person.isHouseholdMember
        if let target = person.nutritionTarget {
            if let existing = nutritionTarget {
                existing.update(from: target)
            } else {
                let created = NutritionTargetRecord(from: target)
                modelContext?.insert(created)
                nutritionTarget = created
            }
        } else if let removed = nutritionTarget {
            nutritionTarget = nil
            modelContext?.delete(removed)
        }
    }

    /// The person this record holds, with the related target when there is one.
    public func toDomain() -> Person {
        Person(
            id: PersonID(rawValue: identifier),
            name: name,
            isHouseholdMember: isHouseholdMember,
            nutritionTarget: nutritionTarget?.toDomain()
        )
    }
}
