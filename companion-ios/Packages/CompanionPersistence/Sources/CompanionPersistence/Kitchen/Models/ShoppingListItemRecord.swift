import Foundation
import SwiftData

/// The stored form of a `ShoppingListItem`.
@Model
public final class ShoppingListItemRecord {
    /// The domain identifier (`ShoppingListItemID.rawValue`).
    public var identifier: String = ""
    /// The identifier of the ingredient to buy (`IngredientID.rawValue`).
    public var ingredientIdentifier: String = ""
    /// How much to buy, in the base unit of its family.
    public var quantityBaseAmount: Double = 0
    /// The `QuantityFamily` raw value of the amount.
    public var quantityFamilyRaw: String = "count"
    /// The identifier of the matching Reminders item, when synced.
    public var reminderIdentifier: String? = nil
    /// The `ShoppingListItemState` raw value.
    public var stateRaw: String = "open"
    /// The `ShoppingListItemOrigin` raw value.
    public var originRaw: String = "manual"

    /// The ingredient; the inverse is `IngredientRecord.shoppingListItems`.
    public var ingredient: IngredientRecord? = nil

    /// Creates an empty record; every property starts at its default value.
    public init() {}
}
