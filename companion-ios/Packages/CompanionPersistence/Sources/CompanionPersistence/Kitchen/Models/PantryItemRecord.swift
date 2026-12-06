import Foundation
import SwiftData

/// A tracked perishable in the pantry: which ingredient, and when its stock was last counted.
///
/// Only tracked perishables have one; stock itself is the sum of `PantryAdjustmentRecord` entries, never stored
/// here. The ingredient is the key. CloudKit cannot enforce one item per ingredient, so readers must tolerate
/// duplicates after a sync (for example by keeping the latest `lastCountedAtSeconds`).
@Model
public final class PantryItemRecord {
    /// The identifier of the ingredient (`IngredientID.rawValue`).
    public var ingredientIdentifier: String = ""
    /// When the stock was last counted, as seconds since 1 January 1970 UTC; nil when it has never been counted.
    public var lastCountedAtSeconds: Double? = nil

    /// The ingredient; the inverse is `IngredientRecord.pantryItems`.
    public var ingredient: IngredientRecord? = nil

    /// Creates an empty record; every property starts at its default value.
    public init() {}
}
