import CompanionDomain
import Foundation
import SwiftData

extension ShoppingListItemRecord: DomainMappedRecord {
    /// The domain value this record stores.
    public typealias DomainValue = ShoppingListItem

    /// Creates a record holding every field of the item; call `resolveRelationships(in:)` after inserting it.
    public convenience init(from item: ShoppingListItem) {
        self.init()
        update(from: item)
    }

    /// Overwrites every stored field with the item, and drops a linked ingredient that no longer matches.
    public func update(from item: ShoppingListItem) {
        identifier = item.id.rawValue
        ingredientIdentifier = item.ingredient.rawValue
        quantityBaseAmount = item.quantity.baseAmount
        quantityFamilyRaw = item.quantity.family.rawValue
        reminderIdentifier = item.reminderIdentifier
        stateRaw = item.state.rawValue
        originRaw = item.origin.rawValue
        if let linked = ingredient, linked.identifier != ingredientIdentifier { ingredient = nil }
    }

    /// The item this record holds, built from the stored identifier (it does not need the relationship).
    public func toDomain() -> ShoppingListItem {
        ShoppingListItem(
            id: ShoppingListItemID(rawValue: identifier),
            ingredient: IngredientID(rawValue: ingredientIdentifier),
            quantity: StoredQuantity.quantity(baseAmount: quantityBaseAmount, familyRaw: quantityFamilyRaw),
            reminderIdentifier: reminderIdentifier,
            state: ShoppingListItemState(rawValue: stateRaw) ?? StoredEnumFallback.shoppingState,
            origin: ShoppingListItemOrigin(rawValue: originRaw) ?? StoredEnumFallback.shoppingOrigin
        )
    }

    /// Links the ingredient named by the stored identifier; a missing one stays nil.
    public func resolveRelationships(in context: ModelContext) throws {
        if ingredient?.identifier != ingredientIdentifier {
            ingredient = try IngredientRecord.first(withIdentifier: ingredientIdentifier, in: context)
        }
    }
}
