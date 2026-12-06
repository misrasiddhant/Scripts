import Foundation
import SwiftData

/// The stored form of a `RecipeIngredient` line.
///
/// The recipe and ingredient are kept twice: as identifiers (the source of truth for `toDomain()`, so a line still
/// maps while CloudKit has not delivered its recipe yet) and as relationships (for cascade deletes and navigation),
/// which `resolveRelationships(in:)` sets from the identifiers.
@Model
public final class RecipeIngredientRecord {
    /// The domain identifier (`RecipeIngredientID.rawValue`).
    public var identifier: String = ""
    /// The identifier of the recipe this line belongs to (`RecipeID.rawValue`).
    public var recipeIdentifier: String = ""
    /// The identifier of the ingredient used (`IngredientID.rawValue`).
    public var ingredientIdentifier: String = ""
    /// The amount in the base unit of its family, for the recipe's base servings.
    public var quantityBaseAmount: Double = 0
    /// The `QuantityFamily` raw value of the amount.
    public var quantityFamilyRaw: String = "count"
    /// Whether the app guessed the amount.
    public var isEstimated: Bool = false
    /// A preparation note such as "finely chopped".
    public var preparationNote: String? = nil

    /// The recipe this line belongs to; the inverse is `RecipeRecord.ingredientLines`.
    public var recipe: RecipeRecord? = nil
    /// The ingredient used; the inverse is `IngredientRecord.recipeLines`.
    public var ingredient: IngredientRecord? = nil

    /// Creates an empty record; every property starts at its default value.
    public init() {}
}
