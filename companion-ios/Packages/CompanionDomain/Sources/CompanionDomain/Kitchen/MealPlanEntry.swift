/// One planned meal on one day.
public struct MealPlanEntry: Sendable, Hashable, Codable {
    /// The stable identifier.
    public let id: MealPlanEntryID
    /// The day of the meal.
    public let date: CalendarDay
    /// Lunch or dinner.
    public let slot: MealSlot
    /// The recipe to cook or reheat.
    public let recipe: RecipeID
    /// How many servings.
    public let servings: Int
    /// Cooked fresh or leftover.
    public let kind: MealKind
    /// For a leftover lunch, the dinner entry it came from.
    public let sourceEntry: MealPlanEntryID?
    /// Planned, cooked or skipped.
    public let status: MealStatus

    /// Creates a meal plan entry.
    public init(
        id: MealPlanEntryID,
        date: CalendarDay,
        slot: MealSlot,
        recipe: RecipeID,
        servings: Int,
        kind: MealKind,
        sourceEntry: MealPlanEntryID?,
        status: MealStatus
    ) {
        self.id = id
        self.date = date
        self.slot = slot
        self.recipe = recipe
        self.servings = servings
        self.kind = kind
        self.sourceEntry = sourceEntry
        self.status = status
    }

    /// Whether this meal reuses leftovers.
    public var isLeftover: Bool {
        kind == .leftover
    }
}
