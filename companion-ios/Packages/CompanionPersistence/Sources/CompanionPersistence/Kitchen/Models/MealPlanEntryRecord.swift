import Foundation
import SwiftData

/// The stored form of a `MealPlanEntry`.
///
/// The day is stored as days since 1970-01-01 (`CalendarDay.daysSinceEpoch`). A leftover lunch points at the dinner
/// it came from through `sourceEntry`, whose inverse is `leftoverEntries`.
@Model
public final class MealPlanEntryRecord {
    /// The domain identifier (`MealPlanEntryID.rawValue`).
    public var identifier: String = ""
    /// The day of the meal, as days since 1970-01-01 (negative before it).
    public var dayNumber: Int = 0
    /// The `MealSlot` raw value.
    public var slotRaw: String = "dinner"
    /// The identifier of the recipe to cook or reheat (`RecipeID.rawValue`).
    public var recipeIdentifier: String = ""
    /// How many servings.
    public var servings: Int = 0
    /// The `MealKind` raw value.
    public var kindRaw: String = "cooked"
    /// For a leftover, the identifier of the dinner entry it came from.
    public var sourceEntryIdentifier: String? = nil
    /// The `MealStatus` raw value.
    public var statusRaw: String = "planned"

    /// The recipe; the inverse is `RecipeRecord.mealPlanEntries`.
    public var recipe: RecipeRecord? = nil
    /// For a leftover, the dinner entry it came from; the inverse is `leftoverEntries`.
    public var sourceEntry: MealPlanEntryRecord? = nil

    /// Leftover entries made from this dinner; deleting the dinner keeps them (their link becomes nil).
    @Relationship(deleteRule: .nullify, inverse: \MealPlanEntryRecord.sourceEntry)
    public var leftoverEntries: [MealPlanEntryRecord]? = []

    /// Ledger entries this meal caused; deleting the entry keeps them (their link becomes nil).
    @Relationship(deleteRule: .nullify, inverse: \PantryAdjustmentRecord.mealPlanEntry)
    public var pantryAdjustments: [PantryAdjustmentRecord]? = []

    /// Creates an empty record; every property starts at its default value.
    public init() {}
}
