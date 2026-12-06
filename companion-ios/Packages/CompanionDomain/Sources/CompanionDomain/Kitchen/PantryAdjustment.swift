/// One signed change to the stock of an ingredient; stock equals the sum of its changes (the ledger is built elsewhere).
public struct PantryAdjustment: Sendable, Hashable, Codable {
    /// The stable identifier.
    public let id: PantryAdjustmentID
    /// The ingredient whose stock changed.
    public let ingredient: IngredientID
    /// The signed change: positive adds stock, negative uses it.
    public let change: AnyQuantity
    /// Why the stock changed.
    public let reason: AdjustmentReason
    /// The meal that caused it, when there is one.
    public let mealPlanEntry: MealPlanEntryID?
    /// When it was recorded.
    public let createdAt: Timestamp

    /// Creates a pantry adjustment.
    public init(
        id: PantryAdjustmentID,
        ingredient: IngredientID,
        change: AnyQuantity,
        reason: AdjustmentReason,
        mealPlanEntry: MealPlanEntryID?,
        createdAt: Timestamp
    ) {
        self.id = id
        self.ingredient = ingredient
        self.change = change
        self.reason = reason
        self.mealPlanEntry = mealPlanEntry
        self.createdAt = createdAt
    }
}
