import Foundation
import SwiftData

/// The stored form of a `Recipe`, synced to the private CloudKit database.
///
/// Steps and tags are stored as JSON arrays of strings (see `StoredStringList`), which also keeps the step order,
/// because CloudKit does not keep the order of to-many relationships.
@Model
public final class RecipeRecord {
    /// The domain identifier (`RecipeID.rawValue`).
    public var identifier: String = ""
    /// The recipe title.
    public var title: String = ""
    /// The `Cuisine` raw value.
    public var cuisineRaw: String = "indian"
    /// How many servings the ingredient amounts make.
    public var baseServings: Int = 0
    /// The steps, in order, as a JSON array of strings.
    public var stepsEncoded: String = "[]"
    /// The web address of the source, as text.
    public var sourceURL: String? = nil
    /// Preparation time in minutes.
    public var prepMinutes: Int = 0
    /// The tags as a JSON array of strings.
    public var tagsEncoded: String = "[]"

    /// The ingredient lines of this recipe; they are deleted with it.
    @Relationship(deleteRule: .cascade, inverse: \RecipeIngredientRecord.recipe)
    public var ingredientLines: [RecipeIngredientRecord]? = []

    /// Meal plan entries that cook or reheat this recipe; deleting the recipe keeps them (their link becomes nil).
    @Relationship(deleteRule: .nullify, inverse: \MealPlanEntryRecord.recipe)
    public var mealPlanEntries: [MealPlanEntryRecord]? = []

    /// Creates an empty record; every property starts at its default value.
    public init() {}
}
