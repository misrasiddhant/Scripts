import CompanionDomain
import Foundation
import SwiftData

extension IngredientRecord: DomainMappedRecord {
    /// The domain value this record stores.
    public typealias DomainValue = Ingredient

    /// Creates a record holding every field of the ingredient.
    public convenience init(from ingredient: Ingredient) {
        self.init()
        update(from: ingredient)
    }

    /// Overwrites every stored field with the ingredient; nutrition is stored as four values that are all nil or all
    /// set.
    public func update(from ingredient: Ingredient) {
        identifier = ingredient.id.rawValue
        name = ingredient.name
        aliasesEncoded = StoredStringList.encode(ingredient.aliases)
        categoryRaw = ingredient.category.rawValue
        storageRaw = ingredient.storage.rawValue
        isTracked = ingredient.isTracked
        nutritionCaloriesKilocalories = ingredient.nutritionPer100g?.caloriesKilocalories
        nutritionProteinGrams = ingredient.nutritionPer100g?.proteinGrams
        nutritionCarbsGrams = ingredient.nutritionPer100g?.carbsGrams
        nutritionFatGrams = ingredient.nutritionPer100g?.fatGrams
        densityGramsPerMillilitre = ingredient.densityGramsPerMillilitre
        typicalPackSizeBaseAmount = ingredient.typicalPackSize.baseAmount
        typicalPackSizeFamilyRaw = ingredient.typicalPackSize.family.rawValue
    }

    /// The ingredient this record holds; nutrition is nil unless all four nutrition values are stored.
    public func toDomain() -> Ingredient {
        Ingredient(
            id: IngredientID(rawValue: identifier),
            name: name,
            aliases: StoredStringList.decode(aliasesEncoded),
            category: IngredientCategory(rawValue: categoryRaw) ?? StoredEnumFallback.category,
            storage: CompanionDomain.Storage(rawValue: storageRaw) ?? StoredEnumFallback.storage,
            isTracked: isTracked,
            nutritionPer100g: storedNutrition,
            densityGramsPerMillilitre: densityGramsPerMillilitre,
            typicalPackSize: StoredQuantity.quantity(
                baseAmount: typicalPackSizeBaseAmount, familyRaw: typicalPackSizeFamilyRaw)
        )
    }

    /// The nutrition values when all four are stored, otherwise nil.
    private var storedNutrition: NutritionPer100g? {
        guard let calories = nutritionCaloriesKilocalories,
            let protein = nutritionProteinGrams,
            let carbs = nutritionCarbsGrams,
            let fat = nutritionFatGrams
        else { return nil }
        return NutritionPer100g(caloriesKilocalories: calories, proteinGrams: protein, carbsGrams: carbs, fatGrams: fat)
    }
}
