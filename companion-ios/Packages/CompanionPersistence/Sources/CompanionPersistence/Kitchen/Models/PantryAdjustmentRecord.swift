import Foundation
import SwiftData

/// The stored form of a `PantryAdjustment`, one signed entry in the pantry ledger.
///
/// The change is stored as a signed base-unit amount plus its family; the time as seconds since 1970.
@Model
public final class PantryAdjustmentRecord {
    /// The domain identifier (`PantryAdjustmentID.rawValue`).
    public var identifier: String = ""
    /// The identifier of the ingredient whose stock changed (`IngredientID.rawValue`).
    public var ingredientIdentifier: String = ""
    /// The signed change in the base unit of its family.
    public var changeBaseAmount: Double = 0
    /// The `QuantityFamily` raw value of the change.
    public var changeFamilyRaw: String = "count"
    /// The `AdjustmentReason` raw value.
    public var reasonRaw: String = "manual"
    /// The identifier of the meal that caused it, when there is one.
    public var mealPlanEntryIdentifier: String? = nil
    /// When it was recorded, as seconds since 1 January 1970 UTC.
    public var createdAtSeconds: Double = 0

    /// The ingredient; the inverse is `IngredientRecord.pantryAdjustments`.
    public var ingredient: IngredientRecord? = nil
    /// The meal that caused it; the inverse is `MealPlanEntryRecord.pantryAdjustments`.
    public var mealPlanEntry: MealPlanEntryRecord? = nil

    /// Creates an empty record; every property starts at its default value.
    public init() {}
}
