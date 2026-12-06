import CompanionDomain
import Foundation
import SwiftData

extension RecipeIngredientRecord: DomainMappedRecord {
    /// The domain value this record stores.
    public typealias DomainValue = RecipeIngredient

    /// Creates a record holding every field of the line; call `resolveRelationships(in:)` after inserting it.
    public convenience init(from line: RecipeIngredient) {
        self.init()
        update(from: line)
    }

    /// Overwrites every stored field with the line, and drops a linked recipe or ingredient that no longer matches.
    public func update(from line: RecipeIngredient) {
        identifier = line.id.rawValue
        recipeIdentifier = line.recipe.rawValue
        ingredientIdentifier = line.ingredient.rawValue
        quantityBaseAmount = line.quantity.baseAmount
        quantityFamilyRaw = line.quantity.family.rawValue
        isEstimated = line.isEstimated
        preparationNote = line.preparationNote
        if let linked = recipe, linked.identifier != recipeIdentifier { recipe = nil }
        if let linked = ingredient, linked.identifier != ingredientIdentifier { ingredient = nil }
    }

    /// The line this record holds, built from the stored identifiers (it does not need the relationships).
    public func toDomain() -> RecipeIngredient {
        RecipeIngredient(
            id: RecipeIngredientID(rawValue: identifier),
            recipe: RecipeID(rawValue: recipeIdentifier),
            ingredient: IngredientID(rawValue: ingredientIdentifier),
            quantity: StoredQuantity.quantity(baseAmount: quantityBaseAmount, familyRaw: quantityFamilyRaw),
            isEstimated: isEstimated,
            preparationNote: preparationNote
        )
    }

    /// Links the recipe and ingredient records named by the stored identifiers; a missing one stays nil.
    public func resolveRelationships(in context: ModelContext) throws {
        if recipe?.identifier != recipeIdentifier {
            recipe = try RecipeRecord.first(withIdentifier: recipeIdentifier, in: context)
        }
        if ingredient?.identifier != ingredientIdentifier {
            ingredient = try IngredientRecord.first(withIdentifier: ingredientIdentifier, in: context)
        }
    }
}
