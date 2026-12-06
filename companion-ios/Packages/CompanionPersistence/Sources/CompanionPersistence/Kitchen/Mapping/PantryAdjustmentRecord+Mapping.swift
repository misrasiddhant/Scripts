import CompanionDomain
import Foundation
import SwiftData

extension PantryAdjustmentRecord: DomainMappedRecord {
    /// The domain value this record stores.
    public typealias DomainValue = PantryAdjustment

    /// Creates a record holding every field of the adjustment; call `resolveRelationships(in:)` after inserting it.
    public convenience init(from adjustment: PantryAdjustment) {
        self.init()
        update(from: adjustment)
    }

    /// Overwrites every stored field with the adjustment, and drops a linked ingredient or meal that no longer
    /// matches.
    public func update(from adjustment: PantryAdjustment) {
        identifier = adjustment.id.rawValue
        ingredientIdentifier = adjustment.ingredient.rawValue
        changeBaseAmount = adjustment.change.baseAmount
        changeFamilyRaw = adjustment.change.family.rawValue
        reasonRaw = adjustment.reason.rawValue
        mealPlanEntryIdentifier = adjustment.mealPlanEntry?.rawValue
        createdAtSeconds = adjustment.createdAt.secondsSince1970
        if let linked = ingredient, linked.identifier != ingredientIdentifier { ingredient = nil }
        if let linked = mealPlanEntry, linked.identifier != mealPlanEntryIdentifier { mealPlanEntry = nil }
    }

    /// The adjustment this record holds, built from the stored identifiers (it does not need the relationships).
    public func toDomain() -> PantryAdjustment {
        PantryAdjustment(
            id: PantryAdjustmentID(rawValue: identifier),
            ingredient: IngredientID(rawValue: ingredientIdentifier),
            change: StoredQuantity.quantity(baseAmount: changeBaseAmount, familyRaw: changeFamilyRaw),
            reason: AdjustmentReason(rawValue: reasonRaw) ?? StoredEnumFallback.reason,
            mealPlanEntry: mealPlanEntryIdentifier.map { value in MealPlanEntryID(rawValue: value) },
            createdAt: Timestamp(secondsSince1970: createdAtSeconds)
        )
    }

    /// Links the ingredient and, when there is one, the meal named by the stored identifiers; a missing one stays
    /// nil.
    public func resolveRelationships(in context: ModelContext) throws {
        if ingredient?.identifier != ingredientIdentifier {
            ingredient = try IngredientRecord.first(withIdentifier: ingredientIdentifier, in: context)
        }
        if let wanted = mealPlanEntryIdentifier {
            if mealPlanEntry?.identifier != wanted {
                mealPlanEntry = try MealPlanEntryRecord.first(withIdentifier: wanted, in: context)
            }
        } else if mealPlanEntry != nil {
            mealPlanEntry = nil
        }
    }
}
