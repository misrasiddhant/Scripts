import SwiftData

/// The first version of the store: the kitchen models.
///
/// The version and the model list are computed properties rather than stored ones, so Swift 6 strict concurrency
/// sees no shared mutable state.
///
/// While no later step changes a kitchen model, this schema lists the live model classes. When a later step changes
/// a kitchen model's stored properties, copy the old shape of that class into this enum as a nested `@Model` type
/// and list the nested type here, so this version keeps describing the stores already on devices.
public enum KitchenSchemaV1: VersionedSchema {
    /// Version 1.0.0.
    public static var versionIdentifier: Schema.Version {
        Schema.Version(1, 0, 0)
    }

    /// Every kitchen model.
    public static var models: [any PersistentModel.Type] {
        [
            IngredientRecord.self,
            RecipeRecord.self,
            RecipeIngredientRecord.self,
            MealPlanEntryRecord.self,
            PantryAdjustmentRecord.self,
            NutritionTargetRecord.self,
            PersonRecord.self,
            ShoppingListItemRecord.self,
            PantryItemRecord.self,
        ]
    }
}
