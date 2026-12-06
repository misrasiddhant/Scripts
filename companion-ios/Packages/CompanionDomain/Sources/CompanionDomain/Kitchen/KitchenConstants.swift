/// Named household and planning numbers, so no kitchen rule uses a bare number.
public enum KitchenConstants {
    /// People the household cooks for by default.
    public static let defaultHouseholdSize: Int = 2

    /// How many days ahead the shopping list looks.
    public static let shoppingHorizonDays: Int = 7

    /// Grams in one pinch of a dry ingredient.
    public static let pinchInGrams: Double = 0.5

    /// Grams in one handful of fresh herbs.
    public static let handfulOfHerbsInGrams: Double = 10

    /// Daily calories in the default nutrition target.
    public static let defaultCalorieTarget: Int = 2000

    /// Default share of calories from protein, in percent.
    public static let defaultProteinPercent: Int = 20

    /// Default share of calories from carbohydrate, in percent.
    public static let defaultCarbsPercent: Int = 50

    /// Default share of calories from fat, in percent.
    public static let defaultFatPercent: Int = 30

    /// A dinner with leftovers cooks for this many times the household.
    public static let leftoverServingsMultiplier: Int = 2
}
