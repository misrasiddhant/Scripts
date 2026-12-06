import CompanionDomain
import Foundation
import SwiftData

/// The stored state of a tracked perishable: which ingredient, and when its stock was last counted.
///
/// The domain has no `PantryItem` type yet, so this persistence-side value stands in for it. When the domain gains
/// one (with the same two fields), `PantryItemRecord` should map to it instead and this type can go.
public struct PantryItemSnapshot: Sendable, Hashable {
    /// The ingredient this pantry item tracks.
    public let ingredient: IngredientID
    /// When the stock was last counted; nil when it has never been counted.
    public let lastCountedAt: Timestamp?

    /// Creates a pantry item value.
    public init(ingredient: IngredientID, lastCountedAt: Timestamp?) {
        self.ingredient = ingredient
        self.lastCountedAt = lastCountedAt
    }
}

extension PantryItemRecord: DomainMappedRecord {
    /// The value this record stores.
    public typealias DomainValue = PantryItemSnapshot

    /// Creates a record holding every field of the pantry item; call `resolveRelationships(in:)` after inserting it.
    public convenience init(from item: PantryItemSnapshot) {
        self.init()
        update(from: item)
    }

    /// Overwrites every stored field with the pantry item, and drops a linked ingredient that no longer matches.
    public func update(from item: PantryItemSnapshot) {
        ingredientIdentifier = item.ingredient.rawValue
        lastCountedAtSeconds = item.lastCountedAt?.secondsSince1970
        if let linked = ingredient, linked.identifier != ingredientIdentifier { ingredient = nil }
    }

    /// The pantry item this record holds, built from the stored identifier (it does not need the relationship).
    public func toDomain() -> PantryItemSnapshot {
        PantryItemSnapshot(
            ingredient: IngredientID(rawValue: ingredientIdentifier),
            lastCountedAt: lastCountedAtSeconds.map { seconds in Timestamp(secondsSince1970: seconds) }
        )
    }

    /// Links the ingredient named by the stored identifier; a missing one stays nil.
    public func resolveRelationships(in context: ModelContext) throws {
        if ingredient?.identifier != ingredientIdentifier {
            ingredient = try IngredientRecord.first(withIdentifier: ingredientIdentifier, in: context)
        }
    }
}
