/// One item on the shopping list.
public struct ShoppingListItem: Sendable, Hashable, Codable {
    /// The stable identifier.
    public let id: ShoppingListItemID
    /// The ingredient to buy.
    public let ingredient: IngredientID
    /// How much to buy.
    public let quantity: AnyQuantity
    /// The identifier of the matching Reminders item, when synced.
    public let reminderIdentifier: String?
    /// Open or bought.
    public let state: ShoppingListItemState
    /// Whether the app or the user added it.
    public let origin: ShoppingListItemOrigin

    /// Creates a shopping list item.
    public init(
        id: ShoppingListItemID,
        ingredient: IngredientID,
        quantity: AnyQuantity,
        reminderIdentifier: String?,
        state: ShoppingListItemState,
        origin: ShoppingListItemOrigin
    ) {
        self.id = id
        self.ingredient = ingredient
        self.quantity = quantity
        self.reminderIdentifier = reminderIdentifier
        self.state = state
        self.origin = origin
    }
}
