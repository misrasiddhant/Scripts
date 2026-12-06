/// A person's daily calorie target and how those calories split between macronutrients.
public struct NutritionTarget: Sendable, Hashable, Codable {
    /// The stable identifier.
    public let id: NutritionTargetID
    /// The person this target is for.
    public let person: PersonID
    /// Daily calories in kilocalories.
    public let calories: Int
    /// Share of calories from protein, in percent.
    public let proteinPercent: Int
    /// Share of calories from carbohydrate, in percent.
    public let carbsPercent: Int
    /// Share of calories from fat, in percent.
    public let fatPercent: Int
    /// Whether this is the default target rather than one the person set.
    public let isDefault: Bool

    /// Creates a nutrition target.
    public init(
        id: NutritionTargetID,
        person: PersonID,
        calories: Int,
        proteinPercent: Int,
        carbsPercent: Int,
        fatPercent: Int,
        isDefault: Bool
    ) {
        self.id = id
        self.person = person
        self.calories = calories
        self.proteinPercent = proteinPercent
        self.carbsPercent = carbsPercent
        self.fatPercent = fatPercent
        self.isDefault = isDefault
    }

    /// The default target for a person: 2,000 kcal split 50% carbohydrate, 20% protein and 30% fat.
    public static func defaultTarget(id: NutritionTargetID, person: PersonID) -> NutritionTarget {
        NutritionTarget(
            id: id,
            person: person,
            calories: KitchenConstants.defaultCalorieTarget,
            proteinPercent: KitchenConstants.defaultProteinPercent,
            carbsPercent: KitchenConstants.defaultCarbsPercent,
            fatPercent: KitchenConstants.defaultFatPercent,
            isDefault: true
        )
    }

    /// The three macro percentages added together; 100 for a well-formed target.
    public var totalPercent: Int {
        proteinPercent + carbsPercent + fatPercent
    }
}
