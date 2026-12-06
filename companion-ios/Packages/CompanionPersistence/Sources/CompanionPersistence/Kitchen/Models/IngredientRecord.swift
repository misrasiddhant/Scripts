import Foundation
import SwiftData

/// The stored form of a catalogue `Ingredient`, synced to the private CloudKit database.
///
/// Every stored property is optional or has a default value, and every relationship is optional with an inverse,
/// because CloudKit requires both (see `CloudKitSchemaChecklist`). Map to and from the domain value with
/// `init(from:)`, `update(from:)` and `toDomain()`.
@Model
public final class IngredientRecord {
    /// The domain identifier (`IngredientID.rawValue`), not unique-constrained because CloudKit cannot enforce it.
    public var identifier: String = ""
    /// The main name.
    public var name: String = ""
    /// The aliases as a JSON array of strings (see `StoredStringList`), because CloudKit has no plain string list.
    public var aliasesEncoded: String = "[]"
    /// The `IngredientCategory` raw value.
    public var categoryRaw: String = "other"
    /// The `Storage` raw value.
    public var storageRaw: String = "cupboard"
    /// Whether stock is tracked (perishables) or not (staples).
    public var isTracked: Bool = false
    /// Kilocalories per 100 g; nil together with the other three nutrition values when nutrition is unknown.
    public var nutritionCaloriesKilocalories: Double? = nil
    /// Protein grams per 100 g.
    public var nutritionProteinGrams: Double? = nil
    /// Carbohydrate grams per 100 g.
    public var nutritionCarbsGrams: Double? = nil
    /// Fat grams per 100 g.
    public var nutritionFatGrams: Double? = nil
    /// Grams per millilitre, when known.
    public var densityGramsPerMillilitre: Double? = nil
    /// The typical pack size in the base unit of its family (grams, millilitres or a count).
    public var typicalPackSizeBaseAmount: Double = 0
    /// The `QuantityFamily` raw value of the typical pack size.
    public var typicalPackSizeFamilyRaw: String = "count"

    /// Recipe lines that use this ingredient; deleting the ingredient keeps the lines (their link becomes nil).
    @Relationship(deleteRule: .nullify, inverse: \RecipeIngredientRecord.ingredient)
    public var recipeLines: [RecipeIngredientRecord]? = []

    /// Ledger entries for this ingredient; deleting the ingredient keeps them (their link becomes nil).
    @Relationship(deleteRule: .nullify, inverse: \PantryAdjustmentRecord.ingredient)
    public var pantryAdjustments: [PantryAdjustmentRecord]? = []

    /// Shopping list items for this ingredient; deleting the ingredient keeps them (their link becomes nil).
    @Relationship(deleteRule: .nullify, inverse: \ShoppingListItemRecord.ingredient)
    public var shoppingListItems: [ShoppingListItemRecord]? = []

    /// Pantry items for this ingredient, deleted with it; normally one, but CloudKit sync can create duplicates.
    @Relationship(deleteRule: .cascade, inverse: \PantryItemRecord.ingredient)
    public var pantryItems: [PantryItemRecord]? = []

    /// Creates an empty record; every property starts at its default value.
    public init() {}
}
