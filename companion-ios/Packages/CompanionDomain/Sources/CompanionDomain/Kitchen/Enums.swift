/// A cuisine a recipe belongs to.
public enum Cuisine: String, Sendable, Hashable, Codable, CaseIterable {
    /// Indian cooking.
    case indian
    /// Italian cooking.
    case italian
    /// American cooking.
    case american
}

/// Where an ingredient is kept.
public enum Storage: String, Sendable, Hashable, Codable, CaseIterable {
    /// Kept in the fridge.
    case fridge
    /// Kept in the freezer.
    case freezer
    /// Kept in the cupboard.
    case cupboard
}

/// The kind of food an ingredient is, used to group the catalogue and the shopping list.
public enum IngredientCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Vegetables, fruit and fresh herbs.
    case produce
    /// Milk, yoghurt, cheese and other dairy.
    case dairy
    /// Meat and poultry.
    case meat
    /// Fish and seafood.
    case seafood
    /// Rice, pasta, flour, bread and other grains.
    case grains
    /// Lentils, beans and chickpeas.
    case pulses
    /// Dried and ground spices.
    case spices
    /// Stock and broth.
    case broth
    /// Oils and fats.
    case oils
    /// Long-life staples such as salt and sugar.
    case staples
    /// Sauces, condiments and everything else.
    case other
}

/// The meal of the day a plan entry is for.
public enum MealSlot: String, Sendable, Hashable, Codable, CaseIterable {
    /// The midday meal.
    case lunch
    /// The evening meal.
    case dinner
}

/// Whether a plan entry is cooked fresh or reuses leftovers.
public enum MealKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Cooked fresh.
    case cooked
    /// Reheated from an earlier cooked meal.
    case leftover
}

/// Where a plan entry stands.
public enum MealStatus: String, Sendable, Hashable, Codable, CaseIterable {
    /// Planned but not cooked yet.
    case planned
    /// Cooked.
    case cooked
    /// Skipped.
    case skipped
}

/// Why a pantry stock changed.
public enum AdjustmentReason: String, Sendable, Hashable, Codable, CaseIterable {
    /// Used up by cooking a meal.
    case cooked
    /// Added by shopping.
    case bought
    /// Corrected by hand.
    case manual
    /// Marked as out of stock.
    case outOfStock
    /// Thrown away because it expired.
    case expired
}

/// Whether a shopping list item still needs buying.
public enum ShoppingListItemState: String, Sendable, Hashable, Codable, CaseIterable {
    /// Still to buy.
    case open
    /// Already bought.
    case bought
}

/// Who put a shopping list item on the list.
public enum ShoppingListItemOrigin: String, Sendable, Hashable, Codable, CaseIterable {
    /// Added by the app from the meal plan.
    case app
    /// Added by hand.
    case manual
}
