/// Nutrition values for 100 grams of an ingredient.
public struct NutritionPer100g: Sendable, Hashable, Codable {
    /// Energy in kilocalories.
    public let caloriesKilocalories: Double
    /// Protein in grams.
    public let proteinGrams: Double
    /// Carbohydrate in grams.
    public let carbsGrams: Double
    /// Fat in grams.
    public let fatGrams: Double

    /// Creates nutrition values for 100 grams.
    public init(caloriesKilocalories: Double, proteinGrams: Double, carbsGrams: Double, fatGrams: Double) {
        self.caloriesKilocalories = caloriesKilocalories
        self.proteinGrams = proteinGrams
        self.carbsGrams = carbsGrams
        self.fatGrams = fatGrams
    }
}

/// A shared catalogue ingredient; "dhania" and "coriander leaves" are aliases of one ingredient.
public struct Ingredient: Sendable, Hashable, Codable {
    /// The stable identifier.
    public let id: IngredientID
    /// The main name.
    public let name: String
    /// Other names for the same ingredient.
    public let aliases: [String]
    /// The kind of food.
    public let category: IngredientCategory
    /// Where it is kept.
    public let storage: Storage
    /// Whether stock is tracked: true for perishables, false for staples such as salt, oil and spices.
    public let isTracked: Bool
    /// Nutrition per 100 grams, when known.
    public let nutritionPer100g: NutritionPer100g?
    /// Grams per millilitre, when known, for converting between mass and volume.
    public let densityGramsPerMillilitre: Double?
    /// The usual pack size in the shops.
    public let typicalPackSize: AnyQuantity

    /// Creates an ingredient; the caller states `isTracked` explicitly.
    public init(
        id: IngredientID,
        name: String,
        aliases: [String],
        category: IngredientCategory,
        storage: Storage,
        isTracked: Bool,
        nutritionPer100g: NutritionPer100g?,
        densityGramsPerMillilitre: Double?,
        typicalPackSize: AnyQuantity
    ) {
        self.id = id
        self.name = name
        self.aliases = aliases
        self.category = category
        self.storage = storage
        self.isTracked = isTracked
        self.nutritionPer100g = nutritionPer100g
        self.densityGramsPerMillilitre = densityGramsPerMillilitre
        self.typicalPackSize = typicalPackSize
    }
}
