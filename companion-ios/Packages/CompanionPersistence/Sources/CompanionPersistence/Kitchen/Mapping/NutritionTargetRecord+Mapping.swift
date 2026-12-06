import CompanionDomain
import Foundation
import SwiftData

extension NutritionTargetRecord: DomainMappedRecord {
    /// The domain value this record stores.
    public typealias DomainValue = NutritionTarget

    /// Creates a record holding every field of the target.
    public convenience init(from target: NutritionTarget) {
        self.init()
        update(from: target)
    }

    /// Overwrites every stored field with the target; the link to the person is left as it is.
    ///
    /// The link is owned by `PersonRecord.update(from:)` (a person embeds its target) or set by
    /// `resolveRelationships(in:)`, so updating a target never detaches it from its person.
    public func update(from target: NutritionTarget) {
        identifier = target.id.rawValue
        personIdentifier = target.person.rawValue
        calories = target.calories
        proteinPercent = target.proteinPercent
        carbsPercent = target.carbsPercent
        fatPercent = target.fatPercent
        isDefault = target.isDefault
    }

    /// The target this record holds, built from the stored identifiers (it does not need the relationship).
    public func toDomain() -> NutritionTarget {
        NutritionTarget(
            id: NutritionTargetID(rawValue: identifier),
            person: PersonID(rawValue: personIdentifier),
            calories: calories,
            proteinPercent: proteinPercent,
            carbsPercent: carbsPercent,
            fatPercent: fatPercent,
            isDefault: isDefault
        )
    }

    /// Links the person named by the stored identifier, for a target saved on its own; a missing person stays nil.
    ///
    /// `PersonRecord.update(from:)` links its own target, so this is needed only for targets written separately.
    public func resolveRelationships(in context: ModelContext) throws {
        if person?.identifier != personIdentifier {
            person = try PersonRecord.first(withIdentifier: personIdentifier, in: context)
        }
    }
}
